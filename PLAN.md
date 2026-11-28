# PLAN — `#llm` template, ML data on INLAND, learning project skeleton

Status: **done (2026-11-28)** — the user chose `all`, in order; all 14 steps are
built and checked, and nothing is committed: both repos wait for the user's
review. The build notes under the steps list every deviation from their text.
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

- [x] A project created with `nix flake init -t ~/.omni-nix#llm` passes `uv sync` and `just gpu-check` on the GPU.
- [x] The repo's check command passes (evaluation tier, no switch).
- [x] `~/.cache/huggingface` resolves onto INLAND and a cached model loads offline through the old path.
- [x] The test evidence is on INLAND.
- [x] `~/github/projects/llm-lab` exists, with working scripts for workflow steps 1–2 and stubs for steps 3–9.
- [x] No secret touched, nothing made global, and nothing deleted except the two items named in steps 8 and 9. (One observation is recorded under step 14.)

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
- **Project name (user, 2026-11-28):** "llm-lab" (the earlier "llm0lab" was a typo,
  "not llm0lab"). The project is `~/github/projects/llm-lab`.
- **Dead fragments (user, 2026-11-28):** "go ahead with the recommandation" —
  step 6 copies without `*.incomplete`.
- **Run (user, 2026-11-28):** "All, in order" — phases 0 to 3 back to back.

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
- [x] `COPY_OK`, and `ls /mnt/INLAND-500GB/llm` lists `cache data docs evidence runs`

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
- Check: `nix develop ./templates/llm --command bash -c 'echo "$TRITON_LIBCUDA_PATH"; echo "$LD_LIBRARY_PATH" | tr ":" "\n" | head -2; command -v cc; python3 --version; uv --version'`
- [x] first line `/run/opengl-driver/lib`; the library path starts with that dir, then the gcc lib dir, and keeps inherited entries; `cc` resolves; versions print
- Build note (2026-11-28): Nix 2.34 reads a bare `templates/llm` as the GitHub
  shorthand `owner/repo` (`github:NixOS/templates`, ref `llm`, HTTP 422), and it
  refuses a flake file that is not in the git index. The commands use the path
  form `./templates/llm`, and `git add templates/llm` runs before every Nix call.
  Locked nixpkgs: `nixos-26.05.15197.5b31ff946309` (2026-11-24).

#### 3. `templates/llm/` — the Python side

- `pyproject.toml`: copy of `evidence/llm-check/unsloth-proj/pyproject.toml` with `name = "llm-project"`; keep the pins and the explicit index block.
- `.python-version`: `3.12`.
- `.gitignore`: the `#dev` file plus `/unsloth_compiled_cache/`.
- `.envrc`: the `templates/python/.envrc` pattern (`use flake`, then activate `.venv` if present).
- `justfile`: recipes `sync` (`uv sync`) and `gpu-check` (`uv run python scripts/gpu_check.py`), in the `templates/python/justfile` style.
- `scripts/gpu_check.py`: reduced from `evidence/llm-check/gpu_check.py` and `compile_check.py`. Checks: torch import and arch list; `libcuda.so.1` loads; device name, total and free VRAM; bf16 GEMM; Triton JIT compile; `torch.compile`. One `PASS`/`FAIL` line per check, exit 1 if any fails.
- `README.md`: what the shell sets and why, first run (`uv sync`, `just gpu-check`), a pointer to `DEV-ENVIRONMENTS.md`.
- Inside the shell: `nix develop ./templates/llm --command uv lock` (network for metadata).
- Check: `for p in unsloth torch transformers trl xformers bitsandbytes; do grep -A1 "^name = \"$p\"$" templates/llm/uv.lock | sed -n '2p'; done`
- [x] versions are `2026.11.8`, `2.14.1+cu130`, `5.17.0`, `1.15.0`, `0.0.36`, `0.50.2`. If any differs, stop and report; do not re-pin by hand.
- Lock note (build, 2026-11-28): `uv lock` resolved the same 127 packages as the
  tested lock. One marker-restricted entry moved, `uvicorn` 0.54.0 → 0.55.0
  (under `mlx-vlm`, `darwin`/`arm64` only, not installed on this machine).
- Check: `just --justfile templates/llm/justfile --list`
- [x] lists `gpu-check` and `sync`

#### 4. Register the template and document it

- `flake.nix`: one comment line after `#dev` in the templates header, and
  `templates.llm = { path = ./templates/llm; description = "LLM / GPU fine-tuning devShell — python + uv, CUDA and Triton wired (no image)"; };`
  before `templates.default`.
- `README.md`: one line in the repo tree (before `dev/`), and `#llm` mentioned in the "Create a NEW project" paragraph and its init comment.
- `DEV-ENVIRONMENTS.md`: a table row; `#llm` in the init block and its `git add` hint (`flake.nix .envrc pyproject.toml uv.lock .python-version justfile scripts`); the "Templates available" line; a short "LLM / GPU projects (`#llm`)" section of at most 25 lines following the file's existing style.
- Check: `git add PLAN.md flake.nix README.md DEV-ENVIRONMENTS.md templates/llm && nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel`
- [x] build succeeds
- Check: `nix eval --raw .#templates.llm.description && echo` (if `nix eval` cannot select into `templates`, step 5 proves the registration instead)
- [x] prints the description
- Build note (2026-11-28, review): the `git add` hint above now reads `flake.nix flake.lock .envrc pyproject.toml uv.lock .python-version justfile scripts`, in both places, as `templates/llm/README.md` has it from the start. Nix evaluates a git flake from the index: in a scratch copy with `flake.lock` unstaged, `nix flake metadata --no-update-lock-file` reported "requires lock file changes" and began resolving nixpkgs afresh; staged, it used the pinned `nixos-26.05.15197.5b31ff946309`.

#### 5. Prove the template end to end on the GPU

- `mkdir -p /tmp/opencode/llm-tpl-test && cd /tmp/opencode/llm-tpl-test && git init -q && nix flake init -t ~/.omni-nix#llm && git add -A`
- `nix develop --command bash -c 'uv sync && uv run python scripts/gpu_check.py'` (wheels are cached; uv may fetch index metadata)
- Check: the exit status of that command and its output
- [x] exit 0 and every line says `PASS` (all six check lines; re-run after a wording fix in the bf16 line)

### Phase 2 — Hugging Face cache to INLAND (outside the repo)

#### 6. Copy the cache

- Ask the user first that no ML job of theirs is running.
- `mountpoint -q /mnt/INLAND-500GB && df --output=avail -BG /mnt/INLAND-500GB | tail -1` (needs 60 G or more)
- `rsync -aH --exclude='*.incomplete' --info=stats2 ~/.cache/huggingface/ /mnt/INLAND-500GB/llm/cache/huggingface/`
  (the 115 dead fragments, 16.9 GB, stay behind; about 33 GB is copied)
- Check: `[ "$(find ~/.cache/huggingface -not -name '*.incomplete' | wc -l)" = "$(find /mnt/INLAND-500GB/llm/cache/huggingface | wc -l)" ] && echo COUNT_OK`
- Check: `rsync -anc --exclude='*.incomplete' --info=stats2 ~/.cache/huggingface/ /mnt/INLAND-500GB/llm/cache/huggingface/ | grep 'Number of regular files transferred'` (reads both copies; a few minutes)
- [x] `COUNT_OK`, and the checksum run reports `Number of regular files transferred: 0` (416 = 416 entries; 36.75 GB copied)
- Check: `[ "$(find -L ~/.cache/huggingface/hub -type l | wc -l)" = "$(find -L /mnt/INLAND-500GB/llm/cache/huggingface/hub -type l | wc -l)" ] && echo LINKS_OK`
- [x] `LINKS_OK`, and the destination count is 0 (a higher count means a link points to an excluded fragment: stop and report) (source 0, destination 0)

#### 7. Switch the path and verify through the old location

- `mv ~/.cache/huggingface ~/.cache/huggingface.old && ln -s /mnt/INLAND-500GB/llm/cache/huggingface ~/.cache/huggingface` (a rename and a symlink; nothing deleted)
- Check, in `/tmp/opencode/llm-tpl-test`:
  `HF_HUB_OFFLINE=1 nix develop --command bash -c 'uv run python -c "import glob, huggingface_hub as h, safetensors as s; p = h.snapshot_download(\"unsloth/Qwen3-0.6B-unsloth-bnb-4bit\", local_files_only=True); print(p); f = s.safe_open(glob.glob(p + \"/*.safetensors\")[0], framework=\"pt\"); print(\"tensors\", len(f.keys()))"'`
- [x] prints a snapshot path under `/home/nikos/.cache/huggingface/hub/` and a tensor count above 0 (see the build note: the printed path is the resolved INLAND one; `tensors 1230`, exit 0)
- Check: `readlink -f /home/nikos/.cache/huggingface/hub/models--unsloth--Qwen3-0.6B-unsloth-bnb-4bit/snapshots/*/*.safetensors | head -1`
- [x] starts with `/mnt/INLAND-500GB/llm/cache/huggingface/` (`…/hub/blobs/c7/c791637d…`)
- Build note (2026-11-28): the first check does not print the `/home/nikos/...` path. `snapshot_download` resolves the cache dir with `Path.resolve()` (`huggingface_hub/file_download.py:999`, "make it unique"), so it prints `/mnt/INLAND-500GB/llm/cache/huggingface/hub/models--unsloth--.../snapshots/e86f528...`. That still proves the point: `HF_HOME` and `HF_HUB_CACHE` default to `~/.cache/huggingface`, no `HF_*` variable is set, and the library itself reports the real file on INLAND.

#### 8. Delete the original cache — only after the user says so in chat

- STOP. Show the user the results of step 7 and ask.
- `rm -rf ~/.cache/huggingface.old` (about 50 GB back on the root disk)
- Check: `[ -L ~/.cache/huggingface ] && [ ! -e ~/.cache/huggingface.old ] && echo GONE`
- [x] `GONE` (user said yes in chat; root disk 204G → 154G used)

#### 9. Remove the throwaway project

- `rm -rf /tmp/opencode/llm-tpl-test` (created by step 5)
- Check: `[ ! -e /tmp/opencode/llm-tpl-test ] && echo GONE`
- [x] `GONE`

### Phase 3 — learning project skeleton (outside the repo)

#### 10. Scaffold `~/github/projects/llm-lab` from the template

- `mkdir -p ~/github/projects/llm-lab && cd ~/github/projects/llm-lab && git init -q && nix flake init -t ~/.omni-nix#llm`
- `pyproject.toml`: `name = "llm-lab"`; then `nix develop --command uv lock` with the same pin check as step 3.
- Check: `git -C ~/github/projects/llm-lab status --short`
- [x] lists `flake.nix`, `flake.lock`, `.envrc`, `.gitignore`, `.python-version`, `pyproject.toml`, `uv.lock`, `justfile`, `README.md`, `scripts/` — status shows all ten; six pins identical to step 3; `uv lock` exit 0

#### 11. Project `justfile`: mount guard and workflow recipes

- `data_root := "/mnt/INLAND-500GB/llm"`.
- Recipe `guard`: `mountpoint -q /mnt/INLAND-500GB` or print a refusal naming `data_root` and exit 1.
- Working recipes: `sync`, `gpu-check`, `chat`, `tokens FILE…`.
- Stubs `gen`, `tasks`, `score`, `train MODEL="qwen3-0.6b"`, `export`: print "not written yet — workflow step N, see /mnt/INLAND-500GB/llm/docs/AI-WORKFLOW_v1.md" and exit 1.
- Every recipe that reads or writes data depends on `guard`.
  - Build note (2026-11-28): `tokens FILE…` above is prose. just 1.51.0 rejects
    the ellipsis (`unknown start of token '…'`); the recipe is `tokens +FILE`
    (one or more files). Stubs carry `[no-exit-message]`, so they print only
    their message. `chat` and `tokens` depend on `guard` (the tokenizer comes
    from the cache on INLAND); the stubs touch nothing, so they do not.
  - Build note (2026-11-28, review): `tokens` is a shebang recipe that runs
    `uv run python scripts/02_count_tokens.py "$@"`, and the justfile sets
    `positional-arguments`. The first form, `{{FILE}}`, split a path with a
    space into two arguments; the step 14 edge probe found it. The same probe
    (empty file, CRLF file, missing file, binary file) showed no other defect.
- Check: `just --justfile ~/github/projects/llm-lab/justfile --list`
- [x] lists all recipes — ten: guard, sync, gpu-check, chat, tokens, gen, tasks, score, train, export
- Check: `just --justfile ~/github/projects/llm-lab/justfile gen; echo "exit=$?"`
- [x] the stub message and `exit=1` — same for tasks, score, train, export

#### 12. First two workflow scripts

- `scripts/01_chat.py`: loads `unsloth/Qwen3-0.6B-unsloth-bnb-4bit` (cached) in 4-bit with transformers exactly as `evidence/llm-check/lora_step.py` does; applies the tokenizer's chat template to one prompt; generates at most 64 new tokens; prints the prompt, the answer, and prompt and answer token counts.
- `scripts/02_count_tokens.py`: tokenizer only; for each file given prints lines, bytes, tokens, and how many times it fits in 16,384 tokens.
- Check the kwarg names against the installed transformers 5.17.0 before writing (grep the venv sources; do not rely on memory).
- Check: `cd ~/github/projects/llm-lab && HF_HUB_OFFLINE=1 nix develop --command bash -c 'uv sync && uv run python scripts/01_chat.py && uv run python scripts/02_count_tokens.py README.md flake.nix'`
- [x] `01_chat.py` prints an answer and two token counts; `02_count_tokens.py` prints one line per file with a token count above 0 — exit 0; prompt 29 tokens, answer 19 new tokens; README.md 801, flake.nix 1142. `just chat` and `just tokens` also exit 0

#### 13. Project README

- Short: what the project is, the order of work (point to the workflow doc), how to run (`uv sync`, `just --list`).
- `git -C ~/github/projects/llm-lab add -A` (no commit; that is the user's call)
- Check: `git -C ~/github/projects/llm-lab status --short | wc -l`
- [x] more than 0, and no `.venv/` in the list — 12 entries staged, 0 commits

#### 14. Review

- Run the `reviewer` subagent on `git -C ~/.omni-nix diff --cached` and fix what it finds.
- Tick the boxes above, then set the Status line.
- [x] review has no open findings

Review note (build, 2026-11-28): the first `reviewer` run had no shell and
  stopped early with two nits; both are fixed (`tokens` row in the project
  README, `flake.lock` in the `DEV-ENVIRONMENTS.md` hints). Its missing checks
  were run by hand: both working trees equal their indexes, `01_chat.py` loads
  the checkpoint exactly like the evidence `lora_step.py`, and the stub numbers
  equal the workflow doc's step headings. A hand-run edge probe (empty, CRLF,
  spaces, missing and binary files) found one real bug, fixed in the justfile
  (see the build note under step 11). A second `reviewer` run on the final
  `01_chat.py`, `02_count_tokens.py`, `justfile` and README table returned
  `OPEN: 0`. Nothing is committed in either repo.
- Open observation for the user: the directory `~/.config/secrets` itself has
  an mtime and ctime of 08:05:41 today, i.e. an entry was added or removed in
  it then. None of its 15 entries has an mtime or ctime after 08:00, no editor
  temp file is there now, and no command of this build names that path. The
  cause was not determined; no secret content was read.

## Tests / verification

- Tier: **evaluation only** (no sudo, no switch). The system build does not change; `templates.llm` is a flake output.
- Per-step check commands are under each step. The decisive one is step 5: a project created with the documented command sees the GPU and compiles with Triton.
- The cache move is proven by step 7: an offline model load through the old path, and `readlink -f` landing on INLAND.

## Out of scope

- `HF_TOKEN` wiring, lm-eval, `xformers` kernels, the uv cache location, WD_BLACK.
- Generator, tasks, scorer, training and export scripts (workflow steps 3–9).
- Deleting the 115 `.incomplete` fragments as a separate act: they are not copied,
  and they go with `~/.cache/huggingface.old` in step 8.
- The Starship plan: its `omni-apply` is still pending and unaffected.

## Risks / open questions

- `nix flake lock` in the template fetches the current 26.05 tarball, which is newer than the repo's own nixpkgs rev. Step 5 tests whatever gets locked.
- `uv lock` re-resolves. If any of the six pins in step 3 moved since 2026-11-28, stop and report.
- When INLAND is not mounted, the `~/.cache/huggingface` symlink dangles. Hugging Face tools then fail instead of filling the root disk. That is the wanted failure, but any other program using the cache fails the same way.
- The copy reads and writes about 33 GB, and the checksum pass reads both copies: expect several minutes.
- `nix eval .#templates.llm.description` was not tried before. Fallback is in step 4.
- The excluded fragments are gone with step 8. An interrupted download that is
  resumed later (granite-4.2-8b, Qwen3-0.6B bf16, gemma-4-E4B) starts from zero.
- Closed 2026-11-28: the project name is `llm-lab`; step 6 excludes `*.incomplete`.

## After the plan (user)

- Say which phase to run: `phase 0`, `phase 1` (steps 2–5), `phase 2` (steps 6–9, with a second OK before step 8), `phase 3` (steps 10–13). `all` runs them in order.
- After the build: `cd ~/github/projects/llm-lab && direnv allow`, then start at workflow step 1.
- Review and commit both repos when you are happy.
