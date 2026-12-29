# LLM template — GPU fine-tuning devShell (python + uv)

One shell, **no image**: Python, `uv` and the wiring that lets a `uv` venv
reach the NVIDIA GPU, plus the scripts that fine-tune a small model (Unsloth)
and turn the result into an Ollama model. Nothing is installed globally.

## What the shell sets, and why

The CUDA wheels in the venv are ordinary binaries: they find their libraries
through the process environment, not through the Nix store. A plain NixOS
terminal hands them nothing, so `flake.nix` exports five variables:

| Variable | Value | Without it |
|---|---|---|
| `LD_LIBRARY_PATH` | `/run/opengl-driver/lib` + Nix's `libstdc++`, then whatever the terminal had | `import torch` fails with `Found no NVIDIA driver`: the driver's `libcuda.so.1` is on no library path |
| `TRITON_LIBCUDA_PATH` | `/run/opengl-driver/lib` | `torch.compile` and Unsloth fail with `FileNotFoundError: '/sbin/ldconfig'`: Triton looks for the driver with a tool NixOS does not have |
| `UV_HTTP_TIMEOUT` | `600` | `uv sync` times out on the large CUDA wheels (cuDNN alone is 527 MB; uv's default is 30 s) |
| `SSL_CERT_FILE` | `/etc/ssl/certs/ca-certificates.crt`, kept when already set | the venv's Python fails every `urllib` HTTPS request with `CERTIFICATE_VERIFY_FAILED`: python-build-standalone looks for `/etc/ssl/cert.pem`, which NixOS has not. `uv`, `requests` and `curl` find a bundle by themselves, so only the stdlib is hit |
| `LLAMA_CPP_SRC` | the pinned llama.cpp source tree in the Nix store | `just export` stops: it runs that tree's `convert_hf_to_gguf.py` |

`/run/opengl-driver/lib` always points at the **running** driver, so nothing
from nixpkgs has to match the kernel module. `mkShell` itself adds a C compiler
and `make` to `PATH`; Triton needs them to build a launcher for every kernel.

`HF_HOME` is not exported here. The shell inherits it from the session — on
this machine `/mnt/INLAND-500GB/hugging_face`, set in
`modules/apps/programming.nix` — and the banner prints it. Elsewhere it is
unset and the Hub cache lands in `~/.cache/huggingface`; a project that wants
a cache of its own exports it in its own `flake.nix`.

## Deps: `pyproject.toml` + `uv.lock`

- `.python-version` is `3.12`: `uv sync` builds `.venv` on uv-managed CPython
  3.12, the interpreter the pinned stack was validated on. Without the file
  `uv` picks its newest managed Python.
- torch and torchvision come from PyTorch's CUDA index, declared
  `explicit = true`, so every other package still resolves from PyPI.
- The deps are not built by Nix (unlike `#python`, which uses uv2nix):
  nixpkgs' `torch` is CPU-only by default.

To change deps: edit `pyproject.toml`, run `uv lock` in the shell, then
`just gpu-check`.

## First run

```bash
nix flake init -t ~/.omni-nix#llm
git add flake.nix flake.lock .envrc pyproject.toml uv.lock .python-version justfile scripts .gitignore README.md
uv sync            # builds .venv from uv.lock (Python 3.12)
just gpu-check     # six PASS lines: the venv sees the GPU and Triton compiles
direnv allow       # from here on the shell and the venv load on cd
```

Then write your chats to `data/train.jsonl` (the format is below) and check
them without touching the GPU: `just train data/train.jsonl 1 --dry-run`.

## Fine-tuning pipeline

```
data/train.jsonl  →  just train          →  outputs/lora/    (adapter)
                                           outputs/merged/  (base + adapter, 16-bit)
                  →  just export         →  outputs/gguf/qwen2.5-1.5b-tuned-q8_0.gguf
                                           outputs/Modelfile
                  →  just ollama-import  →  Ollama model qwen2.5-1.5b-tuned
                  →  just smoke-test     →  all of the above + one chat round trip (needs a clean outputs/)
```

- **Data**: one chat per line,
  `{"messages": [{"role": "user", ...}, {"role": "assistant", ...}]}`. A chat
  may hold several user/assistant turns and an optional leading system
  message. `just train` validates every row before it downloads or trains
  anything (`--dry-run` stops right after that check).
- **`just train [dataset] [epochs] [flags]`**: a LoRA adapter on the base
  model (`model` in the justfile, by default `Qwen/Qwen2.5-1.5B-Instruct`),
  loaded in 16-bit because the model fits the GPU without quantizing. The
  arguments are positional and `scripts/train.py` flags go at the end:
  `just train data/train.jsonl 2 --lr 1e-4`. An earlier tune is never
  overwritten: delete `outputs/lora` and `outputs/merged` first, or pass
  `--output-dir`.
- **Steps**: each conversation is one training row, 8 samples per optimizer
  step, and `--dry-run` prints how many steps a run takes. A handful of chats
  is one or two steps: a test of the pipeline, not a tuned model. A real tune
  needs your own data and enough steps (more data, or more epochs).
- **`just export`**: Ollama cannot load an adapter, so the merged model is
  converted to a GGUF (q8_0). `outputs/Modelfile` gets the chat template and
  system prompt of the official `qwen2.5` Ollama model, vendored under
  `scripts/ollama/` and checked against their SHA-256 before use. The
  `template` and `system` knobs take files of your own, read as written —
  needed when `model` is not a Qwen2.5 one.
- **`just ollama-import`**: `ollama create qwen2.5-1.5b-tuned -f
  outputs/Modelfile` (`tag` in the justfile). Ollama must be running
  (`sudo systemctl start ollama`). It runs as its own user and opens the GGUF
  itself, so every directory of the project path needs the execute bit for
  others (`namei -l outputs/gguf/<file>` shows each one).
- **`just smoke-test`**: the whole chain in one go from a clean `outputs/`
  (it starts with `just train`), ending with one chat request that must stop
  on its own.

Stop Ollama before a real training run. It keeps a loaded model in VRAM for
an hour after the last request: `ollama ps`, then `ollama stop <model>`.

## Layout

```
├── flake.nix            # devShell: python + uv + the five variables
├── pyproject.toml       # ─┐ the pinned stack (torch cu130, unsloth)
├── uv.lock              # ─┘
├── .python-version      # 3.12 → the interpreter uv builds .venv with
├── justfile             # sync / gpu-check / train / export / ollama-import / smoke-test
├── data/train.jsonl     # your training data: one chat per line (not shipped)
└── scripts/
    ├── gpu_check.py     # the smoke test behind `just gpu-check`
    ├── train.py         # LoRA fine-tune → outputs/lora, outputs/merged
    ├── export_ollama.py # merged model → GGUF + outputs/Modelfile
    └── ollama/          # chat template + system prompt of the stock qwen2.5 model
```

> `DEV-ENVIRONMENTS.md` in `~/.omni-nix` has the dev-shell workflow this
> template is part of (section *LLM / GPU projects*): git tracking, direnv,
> troubleshooting.
