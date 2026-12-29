"""Turn the merged fine-tune into a GGUF plus the Modelfile Ollama needs.

    just export        # outputs/gguf/<tag>-q8_0.gguf and outputs/Modelfile

Steps:

  1. check outputs/merged (written by `just train`)
  2. run llama.cpp's convert_hf_to_gguf.py on it -> outputs/gguf/<tag>-q8_0.gguf
  3. write outputs/Modelfile for `ollama create`: that GGUF, a chat template
     and system prompt (by default the ones of the official qwen2.5 Ollama
     model — --template and --system take files of your own), and the sampling
     settings of the `-agent` variants in the NixOS module

Why a GGUF and not a LoRA adapter: Ollama dropped adapter overlays, so a
fine-tune has to arrive as a full merged model. Ollama does not quantize on
import either, so the GGUF is quantized here (q8_0).

The default template and system prompt are vendored under scripts/ollama/ as
exact copies of the Ollama registry blobs for qwen2.5:1.5b, and their SHA-256
is checked before use. Export runs while Ollama may be down, so they cannot be
read from the live model with `ollama show` at this point. A --template or
--system of your own is read as written: the check is for the vendored pair.
"""

from __future__ import annotations

import argparse
import hashlib
import os
import re
import subprocess
import sys
from pathlib import Path

# ============================================================
# SECTION: Constants
# ============================================================

PROJECT_ROOT = Path(__file__).resolve().parent.parent

# Written by `just train`; read here.
MERGED_DIR = PROJECT_ROOT / "outputs" / "merged"
# Written here.
GGUF_DIR = PROJECT_ROOT / "outputs" / "gguf"
MODELFILE_PATH = PROJECT_ROOT / "outputs" / "Modelfile"

# Chat template and system prompt of the official `qwen2.5:1.5b` model: exact
# copies of two blobs of the Ollama registry (library/qwen2.5, tag 1.5b). The
# base model was trained with this template, so the tuned one has to be served
# with it too — and a template typed by hand is one character from broken.
ASSET_DIR = PROJECT_ROOT / "scripts" / "ollama"
TEMPLATE_PATH = ASSET_DIR / "qwen2.5-1.5b.template"
SYSTEM_PATH = ASSET_DIR / "qwen2.5-1.5b.system"
# SHA-256 of the registry blobs (the `digest` values of the registry manifest).
TEMPLATE_SHA256 = "eb4402837c7829a690fa845de4d7f3fd842c2adee476d5341da8a46ea9255175"
SYSTEM_SHA256 = "66b9ea09bd5b7099cbb4fc820f31b575c0366fa439b08245566692c6784e281e"

# q8_0 keeps the quality of the 16-bit merge at about half the size.
GGUF_QUANT = "q8_0"

# The sampling settings of the stock `-agent` models in modules/ollama.nix of
# the flake this template comes from.
TEMPERATURE = "0.6"
REPEAT_PENALTY = "1.15"

# An Ollama model name without its registry part. It becomes part of a file
# name and an argument of `ollama create`, so anything beyond lowercase
# letters, digits, dot, dash and underscore is refused.
TAG_PATTERN = re.compile(r"^[a-z0-9][a-z0-9._-]*$")


# ============================================================
# SECTION: Errors
# ============================================================


class ExportError(RuntimeError):
    """A problem the user must fix: no merged model, no converter, a changed asset.

    main() prints it as a single `error:` line. Anything else is a bug and
    keeps its traceback.
    """


# ============================================================
# SECTION: Arguments
# ============================================================


def parse_args() -> argparse.Namespace:
    """The command line: the Ollama model name, and optionally the two assets."""
    parser = argparse.ArgumentParser(
        description="Turn outputs/merged into a GGUF and the Modelfile for `ollama create`.",
        formatter_class=argparse.ArgumentDefaultsHelpFormatter,
    )
    parser.add_argument("--tag", required=True, help="Ollama model name; the GGUF is named <tag>-<quant>.gguf")
    parser.add_argument("--template", type=Path, default=TEMPLATE_PATH, help="chat template file: the vendored one is checked against its SHA-256, a file of your own is read as written")
    parser.add_argument("--system", type=Path, default=SYSTEM_PATH, help="system prompt file: the same rule as --template")
    args = parser.parse_args()
    if not TAG_PATTERN.fullmatch(args.tag):
        parser.error(f"--tag must match {TAG_PATTERN.pattern}")
    return args


# ============================================================
# SECTION: Inputs
# ============================================================


def read_asset(path: Path, vendored_path: Path, vendored_sha256: str) -> str:
    """Read a template or system prompt: the vendored copy is checked against its SHA-256; a file of your own is read as written."""
    if not path.is_file():
        raise ExportError(f"missing {path}")
    data = path.read_bytes()
    if path.resolve() == vendored_path.resolve():
        digest = hashlib.sha256(data).hexdigest()
        if digest != vendored_sha256:
            raise ExportError(f"{path} does not match the Ollama registry blob it is a copy of (sha256 {digest}, expected {vendored_sha256})")
    return data.decode("utf-8")


def require_merged_model() -> Path:
    """Return MERGED_DIR once it holds what the converter needs."""
    has_weights = MERGED_DIR.is_dir() and any(MERGED_DIR.glob("*.safetensors"))
    if not has_weights or not (MERGED_DIR / "config.json").is_file():
        raise ExportError(f"{MERGED_DIR} is not a merged model — run `just train` first")
    return MERGED_DIR


def find_converter() -> Path:
    """Locate llama.cpp's convert_hf_to_gguf.py.

    The devShell exports LLAMA_CPP_SRC (the pinned llama.cpp source from the
    Nix store), so there is no git clone and nothing to compile.
    """
    source_dir = os.environ.get("LLAMA_CPP_SRC")
    if not source_dir:
        raise ExportError("LLAMA_CPP_SRC is not set — run this inside the devShell (`nix develop`, or direnv)")
    converter = Path(source_dir) / "convert_hf_to_gguf.py"
    if not converter.is_file():
        raise ExportError(f"{converter} does not exist — is LLAMA_CPP_SRC pointing at a llama.cpp source tree?")
    return converter


# ============================================================
# SECTION: GGUF conversion
# ============================================================


def convert_to_gguf(merged_dir: Path, gguf_path: Path, converter: Path) -> None:
    """Run the converter with this script's interpreter (it imports torch)."""
    command = [sys.executable, str(converter), str(merged_dir), "--outfile", str(gguf_path), "--outtype", GGUF_QUANT]
    print(f"running {' '.join(command)}")
    try:
        subprocess.run(command, check=True)
    except subprocess.CalledProcessError as error:
        raise ExportError(f"convert_hf_to_gguf.py failed with exit code {error.returncode}") from error
    if not gguf_path.is_file():
        raise ExportError(f"convert_hf_to_gguf.py reported success but wrote no {gguf_path}")


def render_modelfile(gguf_path: Path, template: str, system: str) -> str:
    """The Modelfile for `ollama create`.

    Ollama reads a value between triple quotes up to the closing triple
    quotes, newlines included, so the template is embedded verbatim. The
    closing quotes sit on the template's last line: anything after them would
    become part of the value.

    FROM is absolute because `ollama create` is run from the project
    directory, and because the server opens the file by this path.
    """
    return (
        "# Generated by scripts/export_ollama.py — edit that script, not this file.\n"
        f"FROM {gguf_path.resolve()}\n"
        "\n"
        f'TEMPLATE """{template}"""\n'
        "\n"
        f'SYSTEM """{system}"""\n'
        "\n"
        f"PARAMETER temperature {TEMPERATURE}\n"
        f"PARAMETER repeat_penalty {REPEAT_PENALTY}\n"
    )


# ============================================================
# SECTION: Entry point
# ============================================================


def main() -> int:
    args = parse_args()
    gguf_path = GGUF_DIR / f"{args.tag}-{GGUF_QUANT}.gguf"
    try:
        # Every check that can fail comes first, so the converter never starts
        # on an input that is not usable.
        merged_dir = require_merged_model()
        converter = find_converter()
        template = read_asset(args.template, TEMPLATE_PATH, TEMPLATE_SHA256)
        system = read_asset(args.system, SYSTEM_PATH, SYSTEM_SHA256)
        GGUF_DIR.mkdir(parents=True, exist_ok=True)
        convert_to_gguf(merged_dir, gguf_path, converter)
        MODELFILE_PATH.write_text(render_modelfile(gguf_path, template, system), encoding="utf-8", newline="\n")
    except ExportError as error:
        print(f"error: {error}", file=sys.stderr)
        return 1

    print(f"wrote  {gguf_path} ({gguf_path.stat().st_size / 2**30:.2f} GiB)")
    print(f"wrote  {MODELFILE_PATH}")
    print(f"next   just ollama-import   (registers {args.tag} with Ollama)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
