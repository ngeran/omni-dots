# PLAN — `#llm` template, ML data on INLAND, learning project skeleton

Status: **planned (2026-11-28)** — no step run yet. The user approves phase by phase.
Date: 2026-11-28
Session scope: new `templates/llm/`, the templates block of `flake.nix`,
`DEV-ENVIRONMENTS.md`, `README.md`; outside the repo `/mnt/INLAND-500GB/llm/`,
`~/.cache/huggingface`, `~/github/projects/llm-lab`, and one throwaway directory
under `/tmp/opencode`.
The previous plan in this file (Starship prompt) is in git history:
`git show 6ecc7b0:PLAN.md`. Its steps are built and still wait for `omni-apply`.

## Goal

Make GPU fine-tuning work from a plain terminal (`#llm` template), move the
Hugging Face cache and the test evidence to INLAND, and scaffold the learning
project that follows `/mnt/INLAND-500GB/llm/docs/AI-WORKFLOW_v1.md`.

## Acceptance criteria

- [ ] A project created with `nix flake init -t ~/.omni-nix#llm` passes `uv sync` and `just gpu-check` on the GPU.
- [ ] The repo's check command passes (evaluation tier, no switch).
- [ ] `~/.cache/huggingface` resolves onto INLAND and a cached model loads offline through the old path.
- [ ] The test evidence is on INLAND.
- [ ] `~/github/projects/llm-lab` exists, with working scripts for workflow steps 1–2 and stubs for steps 3–9.
- [ ] No secret touched, nothing made global, and nothing deleted except the two items named in steps 8 and 9.

## Files to touch

- `templates/llm/flake.nix`, `flake.lock` — the devShell (new)
- `templates/llm/pyproject.toml`, `uv.lock`, `.python-version` — pinned Python stack (new)
- `templates/llm/.envrc`, `.gitignore`, `justfile`, `README.md` — project rails (new)
- `templates/llm/scripts/gpu_check.py` — the smoke test (new)
- `flake.nix` — register `templates.llm` in the templates block only
- `DEV-ENVIRONMENTS.md`, `README.md` — document `#llm`
- Outside the repo: `/mnt/INLAND-500GB/llm/…`, `~/.cache/huggingface` (symlink), `~/github/projects/llm-lab/…`

## Context

Facts verified on 2026-11-28 on this machine (full log: `/tmp/opencode/llm-check/FINDINGS.md`):

- A real terminal has `LD_LIBRARY_PATH` set to the pipewire dir only. So
  `import torch` fails with `Found no NVIDIA driver`: `libcuda.so.1` lives in
  `/run/opengl-driver/lib` (system path, follows the running driver) and is on
  no library path.
- Triton JIT, `torch.compile` and Unsloth all fail with
  `FileNotFoundError: '/sbin/ldconfig'`. Fix: `TRITON_LIBCUDA_PATH=/run/opengl-driver/lib`
  plus a C compiler on `PATH`.
- `pkgs.mkShell { packages = [ python3 uv ]; }` already provides
  gcc-wrapper (cc/gcc/g++), gnumake and binutils. The login shell has none.
- Setting `LD_LIBRARY_PATH` as a `mkShell` attribute (or `env.`) replaces the
  inherited value. A `shellHook` export with `${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}` prepends.
- A bare `uv venv` picks uv-managed Python 3.14.6. A `.python-version` of
  `3.12` selects uv-managed 3.12.13, the interpreter the whole stack was tested on.
- uv index pitfall: `--extra-index-url https://download.pytorch.org/whl/cu130`
  silently downgrades unsloth to 2025.7.2. The correct form is an explicit
  `[[tool.uv.index]]` plus `[tool.uv.sources]` (tested files:
  `/tmp/opencode/llm-check/unsloth-proj/pyproject.toml` and `uv.lock`).
- uv's default HTTP timeout (30 s) failed on the 527 MiB cuDNN wheel.
  `UV_HTTP_TIMEOUT=600` worked.
- Unsloth writes `unsloth_compiled_cache/` into the working directory.
- Tested stack: torch 2.14.1+cu130, torchvision 0.29.1+cu130, unsloth 2026.11.8,
  unsloth-zoo 2026.11.12, transformers 5.17.0, trl 1.15.0, peft 0.22.0,
  accelerate 1.16.0, bitsandbytes 0.50.2, xformers 0.0.36, triton 3.8.0,
  datasets 4.8.5, huggingface-hub 1.33.0.
- Hugging Face cache `~/.cache/huggingface`: 50 GB, of which 35 GB is a shared
  blob store at the top (`hub/blobs/<2 hex>/<sha256>`). Each model folder links
  into it with relative symlinks, so the directory moves only as a whole.
  It also holds 115 dead `*.incomplete` fragments (16.9 GB) from Nov 20–21.
- `/mnt/INLAND-500GB` is `/dev/nvme2n1`, ext4, `nofail`, 344 GB free, owned by
  `nikos`. uv's cache and venvs must share a disk: uv copies instead of
  hardlinking otherwise (uv docs, "Cache directory").
- `templates/dev/` has `flake.nix`, `.envrc`, `.gitignore` and no lock.
  `templates/python/` additionally ships `pyproject.toml`, `uv.lock`,
  `justfile`, `README.md`, `flake.lock`. `CLAUDE.md` lists no templates.
- `PLAN.md` is tracked and clean at `6ecc7b0`.

## Decision log

- **Data on INLAND (user, 2026-11-28):** "to keep the main harddrive out of this
  I was thinking to move all the testing data where the models are in
  /mnt/INLAND-500GB/" — accepted. WD_BLACK was only suggested because it was empty.
- **Go-ahead (user, 2026-11-28):** "go" to writing the workflow doc and this plan.

## Locked decisions

| Decision | Choice |
|---|---|
| Template name | `llm` — `nix flake init -t ~/.omni-nix#llm` |
| Shell packages | `python3`, `uv` only (mkShell already brings cc and make) |
| Variables set by `shellHook` | `TRITON_LIBCUDA_PATH=/run/opengl-driver/lib`; `LD_LIBRARY_PATH=/run/opengl-driver/lib:<stdenv.cc.cc.lib>:<inherited>`; `UV_HTTP_TIMEOUT=600` |
| Interpreter | uv-managed 3.12 via `.python-version` |
| Python stack | the tested pins, with `uv.lock` (unsloth 2026.11.8) |
| PyTorch index | explicit `[[tool.uv.index]]` + `[tool.uv.sources]`, never `--extra-index-url` |
| Template lock | ships `flake.lock`, like `#python` |
| Docs | `DEV-ENVIRONMENTS.md`, `README.md`; `CLAUDE.md` unchanged |
| Hugging Face cache | whole `~/.cache/huggingface` to `/mnt/INLAND-500GB/llm/cache/huggingface`; symlink at the old path; copy, verify, rename, then delete on the user's OK |
| uv cache | stays at `~/.cache/uv` (projects and venvs live on the root disk) |
| Learning project | `~/github/projects/llm-lab`; code and venv on the root disk, data and runs on INLAND |
| Skeleton scope | working scripts for workflow steps 1–2; stubs for steps 3–9 |

## Conventions

- Follow `templates/dev/flake.nix` for the flake comment style and
  `templates/python/justfile` for recipe style.
- The flake reads the git index: `git add` before any check.
- Evaluation only, no sudo, no switch. This plan changes no system output, so
  `omni-apply` is not needed for it.
- Python deps come from `uv` venvs, never pip against Nix python.
- Verify every library kwarg against the installed version before using it;
  the stack is in the throwaway project after step 5.
- No destructive command except the two named in steps 8 and 9. Approving this
  plan approves those two.
- Secrets in `~/.config/secrets/` are not touched. `HF_TOKEN` wiring is out of scope.

## Steps

### Phase 0 — evidence and data folder (outside the repo)

#### 1. Create the INLAND layout and copy the test evidence off `/tmp`

- `mountpoint -q /mnt/INLAND-500GB`
- `mkdir -p /mnt/INLAND-500GB/llm/{cache,data,evidence,runs}` (`docs/` exists)
- `rsync -a /tmp/opencode/llm-check/ /mnt/INLAND-500GB/llm/evidence/llm-check/`
- Leave `/tmp/opencode/llm-check` in place; nothing is deleted here.
- Check: `[ "$(find /tmp/opencode/llm-check | wc -l)" = "$(find /mnt/INLAND-500GB/llm/evidence/llm-check | wc -l)" ] && echo COPY_OK`
- [ ] `COPY_OK`, and `ls /mnt/INLAND-500GB/llm` lists `cache data docs evidence runs`

### Phase 1 — `#llm` template (repo)

#### 2. `templates/llm/flake.nix` — the devShell

- `inputs.nixpkgs.url = "nixpkgs/nixos-26.05"`, one system `x86_64-linux`, as in `templates/dev/flake.nix`.
- `packages = [ python3 uv ]`.
- `shellHook`: export `TRITON_LIBCUDA_PATH="/run/opengl-driver/lib"`; export
  `LD_LIBRARY_PATH="/run/opengl-driver/lib:${lib.makeLibraryPath [ stdenv.cc.cc.lib ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"`
  (this is the `hook` variant of the probe flake in `evidence/llm-check/shelltest/flake.nix`);
  export `UV_HTTP_TIMEOUT="600"`; then a short banner in the `#dev` style.
- Comments explain why each variable exists, in the file's own style.
- `cd templates/llm && nix flake lock` (network: fetches the current 26.05 tarball).
- Check: `git add templates/llm && nix-instantiate --parse templates/llm/flake.nix > /dev/null && echo PARSE_OK`
- Check: `nix develop templates/llm --command bash -c 'echo "$TRITON_LIBCUDA_PATH"; echo "$LD_LIBRARY_PATH" | tr ":" "\n" | head -2; command -v cc; python3 --version; uv --version'`
- [ ] first line `/run/opengl-driver/lib`; the library path starts with that dir, then the gcc lib dir, and keeps inherited entries; `cc` resolves; versions print

#### 3. `templates/llm/` — the Python side

- `pyproject.toml`: copy of `evidence/llm-check/unsloth-proj/pyproject.toml` with `name = "llm-project"`; keep the pins and the explicit index block.
- `.python-version`: `3.12`.
- `.gitignore`: the `#dev` file plus `/unsloth_compiled_cache/`.
- `.envrc`: the `templates/python/.envrc` pattern (`use flake`, then activate `.venv` if present).
- `justfile`: recipes `sync` (`uv sync`) and `gpu-check` (`uv run python scripts/gpu_check.py`), in the `templates/python/justfile` style.
- `scripts/gpu_check.py`: reduced from `evidence/llm-check/gpu_check.py` and `compile_check.py`. Checks: torch import and arch list; `libcuda.so.1` loads; device name, total and free VRAM; bf16 GEMM; Triton JIT compile; `torch.compile`. One `PASS`/`FAIL` line per check, exit 1 if any fails.
- `README.md`: what the shell sets and why, first run (`uv sync`, `just gpu-check`), a pointer to `DEV-ENVIRONMENTS.md`.
- Inside the shell: `nix develop templates/llm --command uv lock` (network for metadata).
- Check: `for p in unsloth torch transformers trl xformers bitsandbytes; do grep -A1 "^name = \"$p\"$" templates/llm/uv.lock | sed -n '2p'; done`
- [ ] versions are `2026.11.8`, `2.14.1+cu130`, `5.17.0`, `1.15.0`, `0.0.36`, `0.50.2`. If any differs, stop and report; do not re-pin by hand.
- Check: `just --justfile templates/llm/justfile --list`
- [ ] lists `gpu-check` and `sync`

#### 4. Register the template and document it

- `flake.nix`: one comment line after `#dev` in the templates header, and
  `templates.llm = { path = ./templates/llm; description = "LLM / GPU fine-tuning devShell — python + uv, CUDA and Triton wired (no image)"; };`
  before `templates.default`.
- `README.md`: one line in the repo tree (before `dev/`), and `#llm` mentioned in the "Create a NEW project" paragraph and its init comment.
- `DEV-ENVIRONMENTS.md`: a table row; `#llm` in the init block and its `git add` hint (`flake.nix .envrc pyproject.toml uv.lock .python-version justfile scripts`); the "Templates available" line; a short "LLM / GPU projects (`#llm`)" section of at most 25 lines following the file's existing style.
- Check: `git add PLAN.md flake.nix README.md DEV-ENVIRONMENTS.md templates/llm && nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel`
- [ ] build succeeds
- Check: `nix eval --raw .#templates.llm.description && echo` (if `nix eval` cannot select into `templates`, step 5 proves the registration instead)
- [ ] prints the description

#### 5. Prove the template end to end on the GPU

- `mkdir -p /tmp/opencode/llm-tpl-test && cd /tmp/opencode/llm-tpl-test && git init -q && nix flake init -t ~/.omni-nix#llm && git add -A`
- `nix develop --command bash -c 'uv sync && uv run python scripts/gpu_check.py'` (wheels are cached; uv may fetch index metadata)
- Check: the exit status of that command and its output
- [ ] exit 0 and every line says `PASS`

### Phase 2 — Hugging Face cache to INLAND (outside the repo)

#### 6. Copy the cache

- Ask the user first that no ML job of theirs is running.
- `mountpoint -q /mnt/INLAND-500GB && df --output=avail -BG /mnt/INLAND-500GB | tail -1` (needs 60 G or more)
- `rsync -aH --info=stats2 ~/.cache/huggingface/ /mnt/INLAND-500GB/llm/cache/huggingface/`
- Check: `[ "$(find ~/.cache/huggingface | wc -l)" = "$(find /mnt/INLAND-500GB/llm/cache/huggingface | wc -l)" ] && echo COUNT_OK`
- Check: `rsync -anc --info=stats2 ~/.cache/huggingface/ /mnt/INLAND-500GB/llm/cache/huggingface/ | grep 'Number of regular files transferred'` (reads both copies; a few minutes)
- [ ] `COUNT_OK`, and the checksum run reports `Number of regular files transferred: 0`
- Check: `[ "$(find -L ~/.cache/huggingface/hub -type l | wc -l)" = "$(find -L /mnt/INLAND-500GB/llm/cache/huggingface/hub -type l | wc -l)" ] && echo LINKS_OK`
- [ ] `LINKS_OK` (both counts 0, or equal)
- Note: this copies the 115 dead `.incomplete` fragments too. The user may prefer `--exclude='*.incomplete'`; ask before step 6 runs.

#### 7. Switch the path and verify through the old location

- `mv ~/.cache/huggingface ~/.cache/huggingface.old && ln -s /mnt/INLAND-500GB/llm/cache/huggingface ~/.cache/huggingface` (a rename and a symlink; nothing deleted)
- Check, in `/tmp/opencode/llm-tpl-test`:
  `HF_HUB_OFFLINE=1 nix develop --command bash -c 'uv run python -c "import glob, huggingface_hub as h, safetensors as s; p = h.snapshot_download(\"unsloth/Qwen3-0.6B-unsloth-bnb-4bit\", local_files_only=True); print(p); f = s.safe_open(glob.glob(p + \"/*.safetensors\")[0], framework=\"pt\"); print(\"tensors\", len(f.keys()))"'`
- [ ] prints a snapshot path under `/home/nikos/.cache/huggingface/hub/` and a tensor count above 0
- Check: `readlink -f /home/nikos/.cache/huggingface/hub/models--unsloth--Qwen3-0.6B-unsloth-bnb-4bit/snapshots/*/*.safetensors | head -1`
- [ ] starts with `/mnt/INLAND-500GB/llm/cache/huggingface/`

#### 8. Delete the original cache — only after the user says so in chat

- STOP. Show the user the results of step 7 and ask.
- `rm -rf ~/.cache/huggingface.old` (about 50 GB back on the root disk)
- Check: `[ -L ~/.cache/huggingface ] && [ ! -e ~/.cache/huggingface.old ] && echo GONE`
- [ ] `GONE`

#### 9. Remove the throwaway project

- `rm -rf /tmp/opencode/llm-tpl-test` (created by step 5)
- Check: `[ ! -e /tmp/opencode/llm-tpl-test ] && echo GONE`
- [ ] `GONE`

### Phase 3 — learning project skeleton (outside the repo)

#### 10. Scaffold `~/github/projects/llm-lab` from the template

- `mkdir -p ~/github/projects/llm-lab && cd ~/github/projects/llm-lab && git init -q && nix flake init -t ~/.omni-nix#llm`
- `pyproject.toml`: `name = "llm-lab"`; then `nix develop --command uv lock` with the same pin check as step 3.
- Check: `git -C ~/github/projects/llm-lab status --short`
- [ ] lists `flake.nix`, `flake.lock`, `.envrc`, `.gitignore`, `.python-version`, `pyproject.toml`, `uv.lock`, `justfile`, `README.md`, `scripts/`

#### 11. Project `justfile`: mount guard and workflow recipes

- `data_root := "/mnt/INLAND-500GB/llm"`.
- Recipe `guard`: `mountpoint -q /mnt/INLAND-500GB` or print a refusal naming `data_root` and exit 1.
- Working recipes: `sync`, `gpu-check`, `chat`, `tokens FILE…`.
- Stubs `gen`, `tasks`, `score`, `train MODEL="qwen3-0.6b"`, `export`: print "not written yet — workflow step N, see /mnt/INLAND-500GB/llm/docs/AI-WORKFLOW_v1.md" and exit 1.
- Every recipe that reads or writes data depends on `guard`.
- Check: `just --justfile ~/github/projects/llm-lab/justfile --list`
- [ ] lists all recipes
- Check: `just --justfile ~/github/projects/llm-lab/justfile gen; echo "exit=$?"`
- [ ] the stub message and `exit=1`

#### 12. First two workflow scripts

- `scripts/01_chat.py`: loads `unsloth/Qwen3-0.6B-unsloth-bnb-4bit` (cached) in 4-bit with transformers exactly as `evidence/llm-check/lora_step.py` does; applies the tokenizer's chat template to one prompt; generates at most 64 new tokens; prints the prompt, the answer, and prompt and answer token counts.
- `scripts/02_count_tokens.py`: tokenizer only; for each file given prints lines, bytes, tokens, and how many times it fits in 16,384 tokens.
- Check the kwarg names against the installed transformers 5.17.0 before writing (grep the venv sources; do not rely on memory).
- Check: `cd ~/github/projects/llm-lab && HF_HUB_OFFLINE=1 nix develop --command bash -c 'uv sync && uv run python scripts/01_chat.py && uv run python scripts/02_count_tokens.py README.md flake.nix'`
- [ ] `01_chat.py` prints an answer and two token counts; `02_count_tokens.py` prints one line per file with a token count above 0

#### 13. Project README

- Short: what the project is, the order of work (point to the workflow doc), how to run (`uv sync`, `just --list`).
- `git -C ~/github/projects/llm-lab add -A` (no commit; that is the user's call)
- Check: `git -C ~/github/projects/llm-lab status --short | wc -l`
- [ ] more than 0, and no `.venv/` in the list

#### 14. Review

- Run the `reviewer` subagent on `git -C ~/.omni-nix diff --cached` and fix what it finds.
- Tick the boxes above, then set the Status line.
- [ ] review has no open findings

## Tests / verification

- Tier: **evaluation only** (no sudo, no switch). The system build does not change; `templates.llm` is a flake output.
- Per-step check commands are under each step. The decisive one is step 5: a project created with the documented command sees the GPU and compiles with Triton.
- The cache move is proven by step 7: an offline model load through the old path, and `readlink -f` landing on INLAND.

## Out of scope

- `HF_TOKEN` wiring, lm-eval, `xformers` kernels, the uv cache location, WD_BLACK.
- Generator, tasks, scorer, training and export scripts (workflow steps 3–9).
- Deleting the 115 `.incomplete` fragments, unless the user picks the exclude option in step 6.
- The Starship plan: its `omni-apply` is still pending and unaffected.

## Risks / open questions

- `nix flake lock` in the template fetches the current 26.05 tarball, which is newer than the repo's own nixpkgs rev. Step 5 tests whatever gets locked.
- `uv lock` re-resolves. If any of the six pins in step 3 moved since 2026-11-28, stop and report.
- When INLAND is not mounted, the `~/.cache/huggingface` symlink dangles. Hugging Face tools then fail instead of filling the root disk. That is the wanted failure, but any other program using the cache fails the same way.
- The copy reads and writes 50 GB, and the checksum pass reads both copies: expect several minutes.
- `nix eval .#templates.llm.description` was not tried before. Fallback is in step 4.
- Open: the project name `llm-lab`, and whether to exclude `*.incomplete` in step 6.

## After the plan (user)

- Say which phase to run: `phase 0`, `phase 1` (steps 2–5), `phase 2` (steps 6–9, with a second OK before step 8), `phase 3` (steps 10–13). `all` runs them in order.
- After the build: `cd ~/github/projects/llm-lab && direnv allow`, then start at workflow step 1.
- Review and commit both repos when you are happy.
