# LLM template — GPU fine-tuning devShell (python + uv)

One shell, **no image**: Python, `uv` and the wiring that lets a `uv` venv
reach the NVIDIA GPU. For LoRA / QLoRA fine-tuning (Unsloth) and small local
models. Nothing is installed globally.

## What the shell sets, and why

The CUDA wheels in the venv are ordinary binaries: they find their libraries
through the process environment, not through the Nix store. A plain NixOS
terminal hands them nothing, so `flake.nix` exports three variables:

| Variable | Value | Without it |
|---|---|---|
| `LD_LIBRARY_PATH` | `/run/opengl-driver/lib` + Nix's `libstdc++`, then whatever the terminal had | `import torch` fails with `Found no NVIDIA driver`: the driver's `libcuda.so.1` is on no library path |
| `TRITON_LIBCUDA_PATH` | `/run/opengl-driver/lib` | `torch.compile` and Unsloth fail with `FileNotFoundError: '/sbin/ldconfig'`: Triton looks for the driver with a tool NixOS does not have |
| `UV_HTTP_TIMEOUT` | `600` | `uv sync` times out on the large CUDA wheels (cuDNN alone is 527 MB; uv's default is 30 s) |

`/run/opengl-driver/lib` always points at the **running** driver, so nothing
from nixpkgs has to match the kernel module. `mkShell` itself adds a C compiler
and `make` to `PATH`; Triton needs them to build a launcher for every kernel.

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
git add flake.nix flake.lock .envrc pyproject.toml uv.lock .python-version justfile scripts
uv sync            # builds .venv from uv.lock (Python 3.12)
just gpu-check     # six PASS lines: the venv sees the GPU and Triton compiles
direnv allow       # from here on the shell and the venv load on cd
```

## Layout

```
├── flake.nix               # devShell: python + uv + the GPU variables
├── pyproject.toml          # ─┐ the pinned stack (torch cu130, unsloth)
├── uv.lock                 # ─┘
├── .python-version         # 3.12 → the interpreter uv builds .venv with
├── justfile                # sync / gpu-check
└── scripts/gpu_check.py    # the smoke test behind `just gpu-check`
```

> `DEV-ENVIRONMENTS.md` in `~/.omni-nix` has the dev-shell workflow this
> template is part of (section *LLM / GPU projects*): git tracking, direnv,
> troubleshooting.
