"""LoRA fine-tune of a chat model on local data (Unsloth + TRL).

    just train                                     # the defaults below
    just train data/train.jsonl 2 --lr 1e-4            # dataset, epochs, then flags
    uv run python scripts/train.py --dataset data/train.jsonl --dry-run

One JSON chat per line in the dataset file:

    {"messages": [{"role": "user", "content": "..."},
                  {"role": "assistant", "content": "..."}]}

What a run does, in order:

  1. check the arguments
  2. validate the dataset (see validate_conversation) — nothing is downloaded
     or put on the GPU before this passes
  3. load the base model in 16-bit with Unsloth and attach a LoRA adapter
  4. train on the assistant turns only (TRL SFTTrainer)
  5. save two artifacts under <output-dir>:
       lora/     the adapter, to continue training from
       merged/   base + adapter as one 16-bit model — the input of `just export`

Ollama cannot load a LoRA adapter on its own; it needs the merged model, which
is why both are written.

Stop Ollama before a real training run. It keeps a loaded model in VRAM for
an hour after the last request (OLLAMA_KEEP_ALIVE=1h in the NixOS module):

    ollama ps                  # what is loaded
    ollama stop <model>        # or: sudo systemctl stop ollama

--dry-run stops after step 2: it validates the dataset and prints the plan
without importing torch.
"""

from __future__ import annotations

import argparse
import json
import math
import sys
from pathlib import Path
from typing import Any

# ============================================================
# SECTION: Constants
# ============================================================

# One seed for everything that is random (LoRA initialisation, data order).
SEED = 3407

# Every linear layer of the attention and MLP blocks: the standard LoRA target
# set of Qwen2/Qwen3 and Llama-style models; another architecture lists its own names here.
LORA_TARGET_MODULES = [
    "q_proj",
    "k_proj",
    "v_proj",
    "o_proj",
    "gate_proj",
    "up_proj",
    "down_proj",
]

# The roles a dialogue is built from, in this order.
DIALOGUE_ROLES = ("user", "assistant")

# Batch geometry: PER_DEVICE_BATCH_SIZE samples per forward pass, and
# GRADIENT_ACCUMULATION_STEPS passes per optimizer step (8 samples a step).
PER_DEVICE_BATCH_SIZE = 2
GRADIENT_ACCUMULATION_STEPS = 4

# Warm-up steps for the learning-rate schedule, at most a tenth of the run
# (see plan_steps).
MAX_WARMUP_STEPS = 5


# ============================================================
# SECTION: Errors
# ============================================================


class TrainError(RuntimeError):
    """A problem the user must fix: a bad dataset or an occupied output dir.

    main() prints it as a single `error:` line. Anything else is a bug and
    keeps its traceback.
    """


# ============================================================
# SECTION: Dataset validation
# ============================================================


def validate_conversation(row: object, where: str) -> list[dict[str, str]]:
    """Check one dataset row and return its messages, or raise TrainError.

    Rules. A sample that breaks one of them would only fail deep inside the
    trainer, so they are enforced here:
      - the row is an object with the single key "messages"
      - every message is an object with exactly "role" and "content", both
        non-empty strings
      - an optional system message comes first
      - user and assistant then strictly alternate, starting with user and
        ending with assistant (a sample that ends with a question teaches
        nothing)
    """
    if not isinstance(row, dict):
        raise TrainError(f"{where}: expected a JSON object, got {type(row).__name__}")
    if set(row) != {"messages"}:
        raise TrainError(f'{where}: expected exactly the key "messages", got {sorted(map(str, row))}')

    messages = row["messages"]
    if not isinstance(messages, list) or not messages:
        raise TrainError(f'{where}: "messages" must be a non-empty list')

    checked: list[dict[str, str]] = []
    for index, message in enumerate(messages):
        if not isinstance(message, dict) or set(message) != {"role", "content"}:
            raise TrainError(f'{where}: message {index} must have exactly the keys "role" and "content"')
        role, content = message["role"], message["content"]
        if not isinstance(role, str) or not isinstance(content, str) or not content.strip():
            raise TrainError(f"{where}: message {index} needs a non-empty string for role and content")
        checked.append({"role": role, "content": content})

    # The system prompt is optional and comes first; the dialogue follows it.
    has_system = checked[0]["role"] == "system"
    dialogue = checked[1:] if has_system else checked
    if not dialogue or len(dialogue) % 2:
        raise TrainError(f"{where}: must have at least one user/assistant pair and end with an assistant message")
    for index, message in enumerate(dialogue):
        expected = DIALOGUE_ROLES[index % 2]
        role = message["role"]
        if role != expected:
            raise TrainError(f'{where}: message {index + has_system} has role "{role}", expected "{expected}" (user and assistant must alternate)')
    return checked


def load_conversations(dataset_path: Path) -> list[list[dict[str, str]]]:
    """Read the JSONL dataset and return every conversation, validated."""
    if not dataset_path.is_file():
        raise TrainError(f"dataset not found: {dataset_path}")

    conversations: list[list[dict[str, str]]] = []
    with dataset_path.open(encoding="utf-8") as handle:
        for number, line in enumerate(handle, start=1):
            if not line.strip():
                continue  # a blank line between records is not a record
            where = f"{dataset_path} line {number}"
            try:
                row = json.loads(line)
            except json.JSONDecodeError as error:
                raise TrainError(f"{where}: invalid JSON ({error.msg})") from error
            conversations.append(validate_conversation(row, where))

    if not conversations:
        raise TrainError(f"dataset has no records: {dataset_path}")
    return conversations


def describe_conversations(conversations: list[list[dict[str, str]]]) -> str:
    """One line for the dry-run report: counts and the longest message."""
    messages = [message for conversation in conversations for message in conversation]
    assistant_turns = sum(message["role"] == "assistant" for message in messages)
    longest = max(len(message["content"]) for message in messages)
    return f"{len(conversations)} conversations, {assistant_turns} assistant turns, longest message {longest} chars"


# ============================================================
# SECTION: Arguments
# ============================================================


def positive_int(value: str) -> int:
    """argparse type: an integer above zero."""
    try:
        number = int(value)
    except ValueError:
        raise argparse.ArgumentTypeError(f"{value!r} is not an integer") from None
    if number <= 0:
        raise argparse.ArgumentTypeError("must be a positive integer")
    return number


def positive_float(value: str) -> float:
    """argparse type: a number above zero (NaN is not a number, here)."""
    try:
        number = float(value)
    except ValueError:
        raise argparse.ArgumentTypeError(f"{value!r} is not a number") from None
    if not number > 0:
        raise argparse.ArgumentTypeError("must be a positive number")
    return number


def parse_args() -> argparse.Namespace:
    """The command line, with every default visible in --help."""
    parser = argparse.ArgumentParser(
        description="LoRA fine-tune of a chat model on local data (Unsloth + TRL).",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )
    parser.add_argument("--model", default="Qwen/Qwen2.5-1.5B-Instruct", help="base model: a Hugging Face repo id or a local directory")
    parser.add_argument("--dataset", type=Path, required=True, help="JSONL file with one {\"messages\": [...]} chat per line")
    parser.add_argument("--output-dir", type=Path, default=Path("outputs"), help="where the lora/ and merged/ directories are written")
    parser.add_argument("--epochs", type=positive_float, default=1.0, help="training epochs")
    parser.add_argument("--lr", type=positive_float, default=2e-4, help="learning rate")
    parser.add_argument("--lora-r", type=positive_int, default=16, help="LoRA rank; alpha is set to twice this value")
    parser.add_argument("--max-seq-length", type=positive_int, default=2048, help="longer samples are cut to this many tokens")
    parser.add_argument("--dry-run", action="store_true", help="validate the dataset and print the plan, without loading anything")
    return parser.parse_args()


# ============================================================
# SECTION: Output guard
# ============================================================


def check_output_dirs(output_dir: Path) -> tuple[Path, Path]:
    """Return (lora_dir, merged_dir), refusing to overwrite an earlier tune."""
    lora_dir, merged_dir = output_dir / "lora", output_dir / "merged"
    for directory in (lora_dir, merged_dir):
        if directory.is_dir() and any(directory.iterdir()):
            raise TrainError(f"{directory} already holds a tune — delete it, or train into another directory with --output-dir")
    return lora_dir, merged_dir


# ============================================================
# SECTION: Training plan
# ============================================================


def plan_steps(num_samples: int, epochs: float) -> tuple[int, int]:
    """Return (optimizer steps, warm-up steps) of a run.

    The step count follows the HF Trainer's own arithmetic, so that it matches
    the "Total steps" line of the training log: batches of
    PER_DEVICE_BATCH_SIZE samples, GRADIENT_ACCUMULATION_STEPS batches per
    optimizer step, the last partial group included.

    The warm-up is capped at a tenth of the run. TrainingArguments holds the
    learning rate at 0 during the warm-up, so a fixed warm-up longer than the
    run would train nothing: a small dataset packed into a handful of rows
    is ONE step at learning_rate 0, and the merged model is the base model,
    tensor for tensor — which is why this script trains with packing=False.
    """
    batches = math.ceil(num_samples / PER_DEVICE_BATCH_SIZE)
    steps_per_epoch = max(math.ceil(batches / GRADIENT_ACCUMULATION_STEPS), 1)
    total_steps = math.ceil(steps_per_epoch * epochs)
    return total_steps, min(MAX_WARMUP_STEPS, total_steps // 10)


def describe_plan(num_samples: int, epochs: float) -> str:
    """One line for the logs: how many steps a run takes and how it warms up."""
    total_steps, warmup_steps = plan_steps(num_samples, epochs)
    return (
        f"{total_steps} optimizer steps ({num_samples} samples / "
        f"batch {PER_DEVICE_BATCH_SIZE} x {GRADIENT_ACCUMULATION_STEPS}), warm-up {warmup_steps}"
    )


# ============================================================
# SECTION: Training
# ============================================================


def warn_if_truncated(tokenizer: Any, conversations: list[list[dict[str, str]]], max_seq_length: int) -> None:
    """Count the samples that TRL will cut to max_seq_length.

    TRL truncates without saying so. A cut sample loses its final <|im_end|>,
    which is the token that teaches the model to stop.
    """
    lengths = [
        len(tokenizer.apply_chat_template(conversation, tokenize=True, return_dict=False))
        for conversation in conversations
    ]
    too_long = sum(length > max_seq_length for length in lengths)
    print(f"dataset  longest sample {max(lengths)} tokens (limit {max_seq_length})")
    if too_long:
        print(f"warning: {too_long} of {len(lengths)} samples are longer than --max-seq-length and will be cut", file=sys.stderr)


def train(args: argparse.Namespace, conversations: list[list[dict[str, str]]], lora_dir: Path, merged_dir: Path) -> None:
    """Load the base model, attach LoRA, train, then save adapter and merge."""
    # Imported here, not at module level: importing unsloth loads CUDA and
    # patches torch, which --dry-run must not pay for.
    # isort: off
    from unsloth import FastLanguageModel

    # After unsloth, always: it has to patch trl, transformers and peft while
    # they load. Imported later it warns and the run is unoptimised.
    # isort: on
    from datasets import Dataset
    from trl import SFTConfig, SFTTrainer

    model, tokenizer = FastLanguageModel.from_pretrained(
        model_name=args.model,
        max_seq_length=args.max_seq_length,
        # 16-bit, not the default 4-bit: 2 bytes per weight — 3 GB for a 1.5B model,
        # so a 7B one does not fit a 16 GB card; 4-bit base weights would end up in the merged model.
        load_in_4bit=False,
        load_in_16bit=True,
    )
    warn_if_truncated(tokenizer, conversations, args.max_seq_length)

    model = FastLanguageModel.get_peft_model(
        model,
        r=args.lora_r,
        target_modules=LORA_TARGET_MODULES,
        lora_alpha=args.lora_r * 2,  # the usual alpha = 2 * rank
        random_state=SEED,
        max_seq_length=args.max_seq_length,
    )

    _, warmup_steps = plan_steps(len(conversations), args.epochs)
    print(f"train    {describe_plan(len(conversations), args.epochs)}")

    training_args = SFTConfig(
        output_dir=str(lora_dir),
        num_train_epochs=args.epochs,
        max_length=args.max_seq_length,
        per_device_train_batch_size=PER_DEVICE_BATCH_SIZE,
        gradient_accumulation_steps=GRADIENT_ACCUMULATION_STEPS,
        learning_rate=args.lr,
        warmup_steps=warmup_steps,
        lr_scheduler_type="linear",
        optim="adamw_8bit",
        weight_decay=0.01,
        bf16=True,
        # One conversation per training row. Unsloth packs rows by default,
        # which merges a small dataset into a handful of rows and leaves too
        # few steps to train (see plan_steps).
        packing=False,
        # Loss on the assistant turns only: the user turns are not something
        # the model should learn to write.
        assistant_only_loss=True,
        logging_steps=1,
        save_strategy="no",  # the adapter is written once, at the end
        report_to="none",
        seed=SEED,
    )
    trainer = SFTTrainer(
        model=model,
        args=training_args,
        train_dataset=Dataset.from_list([{"messages": conversation} for conversation in conversations]),
        processing_class=tokenizer,
    )
    trainer.train()

    model.save_pretrained(str(lora_dir))
    tokenizer.save_pretrained(str(lora_dir))  # with its tokenizer, to continue training from it
    # Base + adapter as one model. Ollama has no adapter support, so this is
    # what `just export` turns into a GGUF.
    model.save_pretrained_merged(str(merged_dir), tokenizer, save_method="merged_16bit")
    print(f"saved  {lora_dir.resolve()}   adapter")
    print(f"saved  {merged_dir.resolve()}   base + adapter, 16-bit — run `just export` to build the GGUF")


# ============================================================
# SECTION: Entry point
# ============================================================


def main() -> int:
    args = parse_args()
    try:
        conversations = load_conversations(args.dataset)
        lora_dir, merged_dir = check_output_dirs(args.output_dir)
    except TrainError as error:
        print(f"error: {error}", file=sys.stderr)
        return 1

    if args.dry_run:
        print(f"dataset  {args.dataset}: {describe_conversations(conversations)}")
        print(f"model    {args.model}")
        print(f"train    epochs={args.epochs} lr={args.lr} lora_r={args.lora_r} max_seq_length={args.max_seq_length} seed={SEED}")
        print(f"steps    {describe_plan(len(conversations), args.epochs)}")
        print(f"outputs  {lora_dir.resolve()} (adapter), {merged_dir.resolve()} (merged)")
        print("dry run  OK — the dataset is valid; nothing was downloaded or trained")
        return 0

    train(args, conversations, lora_dir, merged_dir)
    return 0


if __name__ == "__main__":
    sys.exit(main())
