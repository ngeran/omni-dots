# PLAN — live ledger (`omni-nix`)

Only two things live here: what is still open, and the plan being worked right now. A finished
plan moves — verbatim — to `docs/plan-archive.md`; a new plan is appended below the last `---`,
in the same format as the archived sections.

## Open items carried over

From the six plans archived on 2026-12-05 (`docs/plan-archive.md`, in file order). "Eyes" boxes
are the user's — the builder cannot tick them.

Builder-side:
- [x] R1 The reviewer run for the Starship ssh-only label (`modules/apps/essentials.nix`,
  committed in `fe10287`). It was blocked on 2026-12-04 by the account limit and never re-run.
  - 2026-12-05: the change is live — `/run/current-system` is the Chromium-plan build, which was
    built from a tree that already contained it.
  - passed — 2026-12-05: reviewer verdict on that block: clean — `ssh_only = true` is a real
    starship option and its default, `$hostname` leading the format leaves no stray space in a
    local shell, no other module is affected. The reviewer's shell was denied, so it read the
    committed end state (the file's last change is `fe10287`); the hunk itself — two comments
    and `ssh_only = false` → `true` — was read by the builder.
- [ ] R2 Back-port into `templates/llm` what the qwen2.5 project gained on 2026-12-12: its `flake.nix`
  exports five variables (`HF_HOME` and `LLAMA_CPP_SRC` for `just export`, besides the template's
  three) and its justfile has `train` / `export` / `ollama-import`. A separate plan — decided
  2026-12-28 during the Unsloth Studio inventory (the last section below). Also for it: the
  `#llm` shell has the same CA-bundle gap as Studio's venv (urllib fails on NixOS; requests is
  fine) — `SSL_CERT_FILE` belongs in its shellHook (the last section, step 4).
- [ ] R3 One Hugging Face cache or two. `~/.cache/huggingface` is a symlink made 2026-11-28 to
  `/mnt/INLAND-500GB/llm/cache/huggingface` — the llm-check workspace's cache, six models, 35 G;
  found 2026-12-28 while building the `hf` plan (the last section below), after the inventory had
  read the symlink as an empty directory. Since that plan `HF_HOME` is
  `/mnt/INLAND-500GB/hugging_face` (new downloads), so the old models leave `hf`'s and Studio's
  view at the next switch — fold the old cache into the new one, point `HF_HOME` at the old one,
  or keep two: the user's call, then a plan.

User-side (eyes):

| Box | What to look at | Archive section |
|---|---|---|
| P3, A4 | A new local terminal shows no hostname label; an ssh login shows `🌐 nixos-btw` | "hostname label" plans |
| F7 | SOFTWARE popup: package-up pill glyph, `APPLICATIONS (3)` | first mddog plan (follow-up) |
| L5 | Web apps show up in the launcher by themselves | Chromium web apps |

- 2026-12-05: the timer half of L5 is confirmed — `systemctl --user list-timers` lists
  `chromium-webapp-unhide.timer` (last run 16:10:45 EST).
- [ ] Commits in `~/.omni-nix` of the closing ledger lines from the Starship, cache-key and
  mddog-v1.11.0 plans.

From the two `llm-gateway` plans archived on 2026-12-23 (`docs/plan-archive.md`, its last two sections; phase 1
first). The wire from OpenCode through the gateway was verified that day against a temporary instance. Left: the
long-running gateway, the two eyes boxes and the rotation's remainder. The eyes boxes are bullets here, not rows of
the table above, because each carries the check that stood in for it:

- [x] Start the gateway when its models are to be used, and leave it open — done 2026-12-26 as a systemd user unit (`home/llm-gateway.nix`, lingering on, port 24681). The
  `gateway*` models stay listed while it is down, but a prompt on any of them retries for about 80–100 s and then
  fails with `ECONNREFUSED` (seen 2026-12-23, exit 1). From an interactive bash (the keys are exported there):
  `cd ~/github/ngeran/llm-gateway && GATEWAY_ADMIN_TOKEN="$(cat ~/.config/secrets/llm_gateway_admin_token)" ./target/debug/llm-gateway config.toml`
  — the documented command; `./target/release/llm-gateway` (built 2026-12-23) served the same live config in the
  smoke test. In the live `config.toml`, `local-qwen`'s only target and `smart`'s first hop is Strata on
  `127.0.0.1:8080` — not running on 2026-12-23, when `smart` fell through to Z.ai `glm-5.4` (cloud credits).
- [ ] Eyes: in the TUI, `/models` → `gateway/smart`, a prompt and a tool. Done on 2026-12-23 in the CLI form
  only (`opencode run`).
- [ ] Eyes: dashboard `http://127.0.0.1:8081/dashboard` (the gateway's `admin_listen` since 2026-12-26) (token = `cat ~/.config/secrets/llm_gateway_admin_token`),
  Providers tab — `zai` shows `env`. The API (`/admin/providers`) said `env` for `zai`, `zai_anthropic` and `nvidia`
  on 2026-12-23.
- [ ] From the 2026-12-22 key rotation (the phase 2 section's note under A2): revoke the old Z.ai and NVIDIA keys
  at their consoles; start the gateway and OpenCode from shells opened after the rotation; delete that session's
  transcript and its `.out` file.
- [ ] In the gateway's live `config.toml` (gitignored, its own repo) three entries are still placeholders or stale,
  left as found on 2026-12-23: the `claude-code` key (`hash = "PASTE_HASH_HERE"`, which no pass matches),
  `claude-local-gw` (still `Qwen4-35B-A3B`, not Strata's real id `qwen4-35b-a3b-ud-q4_k_xl`), and the `openrouter`
  provider (`api_key_env = "OPENROUTER_API_KEY"` — no such variable is exported and no secret file exists).

---

# PLAN — short ledger, gate map in `CLAUDE.md`, nixvim update, Rust toolchain (`nixos-btw`)

Status: **built** (2026-12-05) — every builder step passed; `omni-apply` and the commits stay with the user.
Date: 2026-12-05
Session scope: D1–D2 (docs) → N1–N5 (nixvim) → R0 (Rust review) → RU1–RU7 (the `#rust` template,
built on the choice the user made on 2026-12-05).

## Goal
Stop paying for discovery at the start of every session. Then the two things that were asked
for: bring nixvim up to date, and get a Rust toolchain that fits this repo's rule — nothing
global, every project ships its own shell.

## Background (2026-12-05)
- Getting oriented cost about 1,800 lines of reading: `PLAN.md` 910, `WORKFLOW.md` 515,
  `DEV-ENVIRONMENTS.md` 311, `CLAUDE.md` 90. All six plans in `PLAN.md` were built; what was
  still open is the user's.
- The gate procedure (check → toplevel build → closure diff → reviewer) existed only inside
  finished plan sections. `CLAUDE.md` said there was no check beyond `nixos-rebuild`.
- nixvim: locked `16baff93` (2026-09-10); upstream `main` is `070b345d` (2026-12-04). nixvim's
  plugin modules take their packages from nixpkgs `vimPlugins` by default, so most plugin *code*
  only moves with nixpkgs — locked `113c616` (2026-11-28), channel head `dd3cfca` (2026-12-03).
  nixpkgs is not part of this plan.
- Rust: nothing on the machine — `rustc`, `cargo`, `rustup`, `rust-analyzer`, `cc`, `pkg-config`
  are all missing from `PATH`; no `~/.cargo`, no `~/.rustup`. Nothing in the repo either.

## Acceptance criteria
- [x] A1 `PLAN.md` holds only open items and the plan in progress; the six finished plans are in
  `docs/plan-archive.md` byte for byte.
  — 2026-12-05: the archive body is `cmp`-identical to `git show HEAD:PLAN.md` (910 lines);
  `PLAN.md` is 117 lines.
- [x] A2 `CLAUDE.md` states the gate procedure and `omni-update`; every path in its file map
  exists.
  — 2026-12-05: `check-map.sh` — 86 paths, none missing; `nix flake check` → `all checks passed!`.
- [x] A3 The nixvim input is at upstream `main` (`070b345d`); `nix flake check` and the toplevel
  build pass; the nvim from that build starts headless with its config.
  — 2026-12-05: `nixvim` → `070b345d`; `all checks passed!`; toplevel `6pmgv28q…` built (exit 0);
  the nvim from that build and the live nvim give byte-identical smoke reports, `messages: none`.
- [x] A4 Rust — a `#rust` template whose devShell builds, lints, formats and analyzes a crate with
  the toolchain named in `rust-toolchain.toml`; nixvim highlights Rust and starts rust-analyzer;
  `nix flake check` and the toplevel build pass.
  — 2026-12-05: template proven (RU2, RU4: toolchain 1.100.1 from the toml; run/test/clippy/fmt
  pass; rust-analyzer loads std and reports `E0308`). nvim from toplevel `a90sjc1r…`: a `.rs` buffer
  gets the treesitter highlighter and a clean parse; inside the project `rust_analyzer` attaches in
  0.6 s using the project's own rust-analyzer and reports `E0308` after 1.9 s, `messages: none`;
  outside a project there is no server and nvim says `[rust_analyzer] cargo not found.` (by design).
  `all checks passed!`, build exit 0.

## Files to touch
| File | Change |
|---|---|
| `docs/plan-archive.md` | new: the six finished plans, verbatim |
| `PLAN.md` | open items + this plan |
| `CLAUDE.md` | gate procedure, `omni-update`, file map |
| `flake.lock` | the `nixvim` node and the nodes it owns |
| `modules/apps/nixvim/default.nix` | only if the new nixvim rev renamed an option; RU1: `rust` grammar + `rust_analyzer` LSP |
| `templates/rust/` | new: `rust-toolchain.toml`, `flake.nix`, `flake.lock`, `.envrc`, `.gitignore`, `justfile`, hello crate |
| `flake.nix` | `templates.rust` + one line in the templates comment |
| `DEV-ENVIRONMENTS.md` | a `#rust` row, the scaffold comments, a "Rust" section |

## Steps

#### D1. Archive the finished plans
- [x] D1 `docs/plan-archive.md` = a short header + `PLAN.md` verbatim; the new `PLAN.md` keeps
  only the open items and this plan.
  - verify: the bytes after the header equal `git show HEAD:PLAN.md`; `wc -l PLAN.md`
  - passed — 2026-12-05: a 496-byte header, then the original byte for byte (`cmp`); the archive
    is 922 lines, `PLAN.md` 117.

#### D2. `CLAUDE.md`: gate procedure, `omni-update`, file map
- [x] D2 Edit "Build & deploy"; add a "File map" section; correct two module paths.
  - verify: `/tmp/opencode/ledger-prune/check-map.sh` prints no `MISSING`; `nix flake check` passes
  - passed — 2026-12-05: 86 paths in the map, none missing; `nix flake check` exit 0.
  - 2026-12-05, first use: step 4 said `nix path-info -r result`; a bare `result` is read as a
    flake reference and fails. Changed to the full path and proven with the nixvim build (N2).

#### N1. Update the nixvim input
- [x] N1 `nix flake update nixvim` — this input only. Not `omni-update`: it moves every input
  and switches with no check in between.
  - verify: `git diff flake.lock` leaves the `nixpkgs`, `home-manager` and `stylix` nodes untouched
  - passed — 2026-12-05: three lock nodes moved, all owned by nixvim — `nixvim` `16baff93` →
    `070b345d`, its `flake-parts` `31729ca` → `ea2630b`, its `systems` `c29398b` → `d36eeed`;
    9 lines in, 9 out; `nixpkgs`, `home-manager`, `stylix` untouched.

#### N2. Gates
- [x] N2 `git add flake.lock` → `nix flake check` → toplevel build →
  `/tmp/opencode/nixvim-update/result` → closure diff against `/run/current-system`.
  - verify: `all checks passed!`; build exit 0; the diff lists what the new nixvim rev changed
  - passed — 2026-12-05: `all checks passed!`; build exit 0; closure 2462 → 2462 paths, 15 out,
    15 in: the nixvim wrapper package, `nixvim-print-init`, the generated `init.lua`, the wrapped
    `neovim-0.12.6`, the nixvim manpage and the home-manager plumbing. No plugin package moved —
    the `vim-pack-dir` in the nvim wrapper is the same store path as live. The generated
    `init.lua` differs in one hunk: nixvim's `__nixvim_lsp_on_attach` now wraps the user
    `on_attach` (empty here). Logs: `/tmp/opencode/nixvim-update/`.

#### N3. Smoke test
- [x] N3 The nvim from the build starts headless and loads its config; `:messages` holds no error.
  - verify: `smoke.lua` run against the built nvim and the live one; the two reports are identical
  - passed — 2026-12-05: `nvim --headless -i NONE -u <init.lua>` with scratch XDG dirs — options
    and mapleader from the init applied, its last block ran, 25 of 25 parsers load, treesitter
    highlight attaches for lua/python/nix/markdown, the 10 LSP servers are configured and
    enabled, `messages: none`, stderr empty; the live nvim's report is identical (`diff` empty);
    nothing written under `~/.local/{state,share}/nvim`. The one "unloadable" line in the report
    is nixvim's own guarded probe for the removed `nvim-treesitter.configs` module — the same in
    the live build. Script and reports: `/tmp/opencode/nixvim-update/smoke*.{lua,out}`.

#### N4. Reviewer
- [x] N4 `reviewer` on `git diff --cached`, and on `git show fe10287 -- modules/apps/essentials.nix`
  (that closes R1).
  - passed — 2026-12-05: verdict "request changes" for one docs omission, fixed: `rust` was
    missing from the `templates/` row of the `CLAUDE.md` file map; two nits taken (`omni-apply`
    now quoted as the alias defines it; a stray period in `DEV-ENVIRONMENTS.md`). No code
    finding. The reviewer could not run git (its shell was denied), so the builder ran those
    checks: `flake.lock` moves exactly three nodes (`nixvim`, `flake-parts`, `systems`); 15 files
    staged, all in this plan's four pieces. The same run covered RU6.

#### N5. User
- [ ] N5 `omni-apply`, open nvim for real, commit.

#### R0. Rust — review and recommendation
- [x] R0 Present the review of the rustup `shell.nix` and the options; wait for the user's choice.
  - verify: the review is in the session; the user's answer is recorded below
  - passed — 2026-12-05: reviewed against three scratch runs (`/tmp/opencode/rust/`). The user's
    design works (rustup 1.29.3 downloaded stable 1.100.1 in 17 s, hello built and ran) but: no
    `pkg-config`, so `openssl-sys` fails; both `shellHook` PATH lines add a literal `~/…` when
    `CARGO_HOME`/`RUSTUP_HOME` are unset; `RUSTC_VERSION` is not read by rustup; `cargo` stops
    with "no default is configured" outside a project; the toolchain lands in `~/.rustup` (1.6 GB
    for the default profile), unpinned. No linker package is needed — `mkShell` provides `cc`.
    The user chose: Nix reads `rust-toolchain.toml` through rust-overlay (an input of scaffolded
    projects only, not of this flake).

#### RU1. nixvim: Rust grammar + rust-analyzer
- [x] RU1 `modules/apps/nixvim/default.nix`: `rust` in `grammarPackages`, `rust_analyzer.enable`.
  - verify: the toplevel build passes and its nvim lists the `rust` parser and the server
  - passed — 2026-12-05: build `a90sjc1r…`; its nvim: `parser/rust.so` in the pack dir, highlighter
    active, a `rust_analyzer` client attached to a project file
    (`/tmp/opencode/rust/smoke-B.out`), zero clients on a loose file (`smoke-A.out`). Final form:
    `installCargo = false`, `installRustc = false` (dismisses nixvim's warnings; installing nixpkgs'
    cargo + rustc would add ≈1.85 GB and a second, 1.99 toolchain) and `packageFallback = true`
    (rust-analyzer at the end of PATH, so the project's toolchain wins).

#### RU2. The template
- [x] RU2 `templates/rust/`: `rust-toolchain.toml`, `flake.nix`, `.envrc`, `.gitignore`, `justfile`
  and a hello crate; `flake.lock` generated with `nix flake lock path:…/templates/rust`.
  - verify: `nix flake show` of that path lists `devShells.x86_64-linux.default`
  - passed — 2026-12-05: `nix flake show path:…/templates/rust` → `devShells.x86_64-linux.default:
    development environment 'nix-shell'`. The template's lock: nixpkgs `dd3cfca` (2026-12-03),
    rust-overlay `3c1261f3` (2026-12-05).

#### RU3. Register and document
- [x] RU3 `templates.rust` in `flake.nix`; a `#rust` row and section in `DEV-ENVIRONMENTS.md`.
  - verify: `nix flake show ~/.omni-nix` lists `templates.rust`
  - passed — 2026-12-05: `nix flake show ~/.omni-nix` → `rust: template: Rust devShell — toolchain
    read from rust-toolchain.toml (direnv + nix flake)`; `DEV-ENVIRONMENTS.md` has the row, the
    scaffold comments, a `## 🦀 Rust` section, a troubleshooting row and a what-to-commit bullet.

#### RU4. Prove it the way it is used
- [x] RU4 `git init` in an empty scratch dir → `nix flake init -t ~/.omni-nix#rust` → `git add` →
  from that shell: `cargo run`, `cargo test`, `cargo clippy`, `cargo fmt --check`, rust-analyzer
  on a crate; a crate with `openssl-sys` builds.
  - verify: each command exits 0; the toolchain version is the one in the toml
  - passed — 2026-12-05: fresh scaffold, `nix develop` of that project (`/tmp/opencode/rust/proof2.log`,
    fail flag 0): `rustc 1.100.1`, `cargo 1.100.1`, `rust-analyzer 1.100.1`, all from the one
    `rust-minimal-1.100.1` path the toml selects; `cargo run`, `cargo test` (1 passed), `cargo clippy`,
    `cargo fmt --check` exit 0; rust-analyzer loaded the standard library and reported the deliberate
    `E0308`; a crate using `openssl` builds and runs. Nothing landed in `~/.rustup` or `~/.cargo/bin`.
    Pin check by evaluation only: `channel = "1.99.1"` makes the shell's toolchain input
    `rust-minimal-1.99.1` (not downloaded).

#### RU5. Gates
- [x] RU5 `git add` → `nix flake check` → toplevel build → `/tmp/opencode/rust/result` →
  closure diff against `/run/current-system`.
  - verify: `all checks passed!`; build exit 0; the diff lists the rust parser and rust-analyzer
  - passed — 2026-12-05: every Nix file staged → `all checks passed!`; build exit 0 →
    `/tmp/opencode/rust/result` = `s34lxq9c…-nixos-system-nixos-btw-26.11.20261129.113c616`.
    Closure diff against `/run/current-system`: 22 paths in, 18 out — the nixvim and home-manager
    set from N2, plus four new ones: `tree-sitter-rust`, `rust-analyzer-unwrapped-2026-11-16`, its
    `rust-analyzer` wrapper and `rust-lib-src` (the std sources that wrapper points at). No package
    outside nvim's closure moved. Logs: `/tmp/opencode/rust/`.
  - passed — 2026-12-05, again after RU1's final form: `all checks passed!`; build exit 0 →
    `/tmp/opencode/rust/result` = `a90sjc1r…-nixos-system-nixos-btw-26.11.20261129.113c616`; the four
    nixvim warnings about `cargo`/`rustc` are gone (`grep -c 'relies on'` on the build log: 4 before,
    0 after). Baseline moved meanwhile: at 17:01 the ARTCRAFT popup upgraded PhotoCraft and its
    rebuild switched a system built from the working tree, so the live `van3miikf…` already carries
    this plan's nixvim update and Rust editor support (live `init.lua` = `3yphp9wk…`, the one built
    above). Diff of `a90sjc1r…` against it: 12 paths in, 12 out — home-manager plumbing, the nixvim
    package, the nvim wrapper; the generated `init.lua` is identical. The one behavioural change is
    in the nvim wrapper: rust-analyzer moves from the front of PATH to its end
    (`PATH=$PATH'/nix/store/…-rust-analyzer-2026-11-16/bin'`), so a project's own rust-analyzer wins.

#### RU6. Reviewer
- [x] RU6 `reviewer` on `git diff --cached` (together with N4).
  - passed — 2026-12-05: same run as N4 — the nixvim block and the template came back clean
    (option names real, rust-overlay is not a root input, template files consistent with the
    docs); the docs omission it found is fixed and re-staged.

#### RU7. User
- [ ] RU7 `omni-apply`, open a `.rs` file in nvim, scaffold a first project, commit.

## After the plan (user)
- [ ] `omni-apply`
- [ ] commit in `~/.omni-nix`

---

# PLAN — input refresh: weekly channel + home-manager/stylix `release-26.11` (`nixos-btw`)

Status: **built** (2026-12-06) — check, toplevel and closure diff passed; `omni-apply`, the reboot
and the commit stay with the user.
Date: 2026-12-06
Session scope: the regular package-update question. Two jobs: take the week of `nixos-26.11`
channel updates, and switch home-manager/stylix from `master` to their new `release-26.11`
branches — the follow-up both inputs' comments have asked for since 2026-11-29.

## Goal

Stay current on the channel and end the `master` ride now that stable branches exist, with
zero evaluation warnings and a closure diff that holds no surprises.

## Why now
- `git ls-remote` on 2026-12-06: `nix-community/home-manager` has `release-26.11` (`5c6bfac9`),
  `nix-community/stylix` has `release-26.11` — its tip is `34822163`, the exact commit already locked
  from `master`, so stylix is a URL change only.
- Staying on `master` now means 26.12-era module changes against a 26.11 nixpkgs — the
  mismatch the original upgrade deliberately avoided by using `master` before the branches
  existed.

## Steps

#### 1. Switch the URLs in `flake.nix`
- `home-manager` → `github:nix-community/home-manager/release-26.11`; stylix ditto. Comments
  rewritten with the why (branch cut after release; master would now run ahead of the
  channel).
- [x] done — 2026-12-06

#### 2. `nix flake update`
- [x] done — 2026-12-06: moved `nixpkgs` `113c616` (26.11beta tarball URL) → `dd3cfcaf`
  (`26.11.937`, the channel head the 2026-12-05 plan cites), `home-manager` `5f5abf5e` (master)
  → `5c6bfac9` (release-26.11), `nixos-hardware` `24cfdc1f` → `14eac95b`, `claude-code`
  `6ad63a0c` → `e49d9b4d`, `velocity` → the checkout HEAD `b75efb3f` (moved since 11-28).
  stylix unchanged (`34822163` = its release tip); netwatch/mddog stay on their tags; nixvim
  stays `070b345d` (already upstream main head from the 2026-12-05 plan).

#### 3. Gates
- Check: `nix flake check` exit 0; toplevel build exit 0; zero `evaluation warning:` lines;
  `nix store diff-closures` against `/run/current-system`.
- [x] holds — 2026-12-06: check exit 0; built
  `/nix/store/h93hxl26p618jaglq8jmczc988ivanlk-nixos-system-nixos-btw-26.11.20261203.dd3cfca`
  with 0 warnings; closure diff (`/tmp/opencode/update1206/diff.txt`): linux/initrd
  7.3.6 → 7.3.7, nvidia-open rebuilt for 7.3.7 (same 620.73.04), chromium
  158.0.8127.88 → .107, claude 2.1.269 → 2.1.337, flatpak 1.18.4 → 1.18.6, nodejs-slim
  26.13.1 → 26.14.0, uv 0.13.9 → 0.13.10. Nothing removed, nothing else moved.

#### 4. Reviewer
- [x] done — 2026-12-06: clean — URLs well-formed and lock-consistent; comments accurate;
  ledger honest; two grammar/wording nits in PLAN.md only, no code finding (both fixed).
  Reviewer's shell was denied; verified from the staged files.

## After the plan (user)
- The kernel moves (7.3.6 → 7.3.7), so this one **needs a reboot** after `omni-apply`
  (NVIDIA module is rebuilt for the new kernel; driver version unchanged).
- `sudo nixos-rebuild dry-activate --flake ~/.omni-nix/#$(cat /etc/hostname)` → `omni-apply`
  → `systemctl reboot`; rollback as usual.
- [ ] user applies, reboots and commits

---

# PLAN — opencode 2.4.5 from upstream's source (`nixos-btw`)

Status: **in progress** (2026-12-06) — first gate failed (upstream's pinned hash does not
reproduce); fixed by calling the tag's nix files ourselves with the observed hash. Gate passed
(step 3). `omni-apply` (and the reboot already required by the input-refresh plan above) stay
with the user.
Date: 2026-12-06
Session scope: the user asked to update opencode. The 26.11 channel AND nixos-unstable both
still ship 2.3.0 while upstream is 2.4.5 (2026-12-04), so the channel cannot provide this one.

## Goal

Run opencode 2.4.5 without giving up the one-nixpkgs property for anything that does not need
it: pin upstream's source by tag (like netwatch and mddog) and build their two packaging files
against our nixpkgs — with a documented removal condition (drop the pin when the channel ships
2.4.x).

## Steps

#### 1. Upstream flake evaluates against our 26.11 nixpkgs
- Check: test flake in /tmp/opencode/octest with `inputs.nixpkgs.follows = "nixpkgs"` over
  `github:sst/opencode/v2.4.5`, `nix build --dry-run`.
- [x] holds — 2026-12-06: exit 0; only 2 derivations to build (`opencode-node_modules-2.4.5`,
  `opencode-2.4.5`), 5 cached paths fetched (bun 1.4.4 from the channel works as its toolchain).

#### 2. Wire it in
- `flake.nix`: input `opencode = github:sst/opencode/v2.4.5` + `follows`, comment with the why
  and the drop condition; ONE-nixpkgs comment notes the live exception. `modules/apps/
  opencode.nix`: header takes `inputs`; the let block calls the tag's own
  `nix/node_modules.nix` (with `rev` + `hash` overrides) and `nix/opencode.nix` against our
  nixpkgs — NOT the flake's `packages` output (see step 3's failure); `home.packages` uses the
  resulting `opencodePkg`; the stale "straight from the channel" comment replaced.
  `CLAUDE.md` nixpkgs line updated (also records the 2026-12-06 HM/stylix branch switch).
- [x] done — 2026-12-06

#### 3. Gates
- Failure found first — 2026-12-06: consuming `inputs.opencode.packages.<system>.opencode`
  failed the real build: upstream pins the x86_64-linux node_modules hash in `nix/hashes.json`
  (`sha256-LhAICCt8…`) and the fetch produced `sha256-mdDpx06d…` instead. Not a bun-version
  problem (their pinned nixpkgs has the same bun 1.4.4 as ours), and upstream's `main` has
  since dropped `nix/` entirely — no newer hash to take. Fix: call the tag's
  `nix/node_modules.nix` + `nix/opencode.nix` ourselves against our nixpkgs, passing the hash
  observed on this machine (the mddog-style test override).
- Check: `nix flake check` exit 0; toplevel build exit 0 with the velocity dirty-override;
  zero `evaluation warning:` lines; opencode inside the new system = 2.4.5; closure diff
  against the refresh build shows only the opencode jump.
- [x] holds — 2026-12-06: with the observed-hash wiring, `nix flake check` exit 0; toplevel
  build exit 0 (`/nix/store/i9w5nwk5jhfi00z1vqshndi3wppivzdq-…26.11.20261203.dd3cfca`,
  `/tmp/opencode/update1206/build-oc2.log`), **zero** `evaluation warning:` lines, no hash
  mismatch; closure contains `opencode-2.4.5+891bb1ba`; diff vs the refresh build is exactly
  one line: `opencode: 2.3.0 → 2.4.5+891bb1ba, 8.1 MiB`.

#### 4. Reviewer
- [x] findings fixed — 2026-12-06: verdict "ship" (no blockers). Fixed its two in-scope nits:
  PLAN.md status line said "rebuild running" after the gate had passed, and CLAUDE.md said
  "comes from upstream's flake" where the code bypasses that flake's outputs (source pin +
  observed-hash callPackage). Its third nit (CLAUDE.md model-name list predates the module's
  current model set) is pre-existing docs drift, deferred to a docs pass.


## After the plan (user)
- Same apply sequence as the refresh plan; this rolls up into the same `omni-apply` + reboot.
- If opencode 2.4.5 misbehaves: `sudo nixos-rebuild switch --rollback` restores 2.3.0.
- [ ] user applies with the refresh plan and commits

---

# PLAN — mddog updates from the SOFTWARE popup, not by hand (`nixos-btw` + velocity)

Status: **built and gated, awaiting `omni-apply` + commits** (2026-12-07)
Date: 2026-12-07
Session scope: the user asked how to make mddog's install automatic instead of manual, and chose
"one-click via artcraft-upgrade" (not the unattended timer, not tracking `main`).

## Goal

The outdated mddog row in the ArtCraft popup becomes an ordinary UPDATE target: `artcraft-upgrade`
rewrites the tag-pinned flake input in `flake.nix`, re-locks it with `nix flake update mddog`,
stages both files (the rebuild reads the git index) and then runs the same `/etc/artcraft-switch`
rebuild as the AppImage rows. `programs.artcraft.autoUpgrade` stays false, so each bump is still
approved; only the editing/locking/staging becomes automatic.

## Background

- `mddog` is `github:qu8n/mddog/v1.11.0` (`flake.nix`); upstream release `v1.12.0` is out
  (2026-12-06T23:16Z). `omni-update` cannot move it (the tag is immutable) and
  `artcraft-upgrade.sh` filters `kind != "flake"` out of its targets.
- The bar plugin encodes the same rule in three places: `artcraft.mjs` (`canUpgrade`,
  `rowState` → "manual"), `ArtcraftPanel.qml` (`upgradable`, footer text) and the node test.
  Without the plugin half the button cannot appear, so this is a two-repo change.
- Both earlier bumps needed a new NixOS-only test override (procps; a `/bin/bash` skip) — v1.12.0
  is unproven here, so the bump happens through the new path and is gated by a real build.
- A tag that does not build must not wedge later rebuilds, so the script keeps copies of
  `flake.nix`/`flake.lock` and restores them on any failure (the follow-up the archived
  check-only plan named).

## Files to touch

| File | Change |
|---|---|
| `PLAN.md` | this section |
| `home/artcraft/versions.json` | mddog row: `"input": "mddog"`, `"updatable": true` |
| `home/artcraft/scripts/artcraft-check.sh` | copy `updatable` into every status row (default: true for appimage, false for flake) |
| `home/artcraft/scripts/artcraft-upgrade.sh` | flake rows are targets: tag rewrite + `nix flake update` + `git add` + restore-on-failure |
| `home/artcraft/default.nix` | `flakeRoot` option + `ARTCRAFT_FLAKE_ROOT` env; header docs |
| `home/default.nix` | `flakeRoot = "/home/nikos/.omni-nix"` |
| `modules/apps/mddog.nix`, `flake.nix` | comments: bump is one click now, overrides still need review |
| `~/.config/quickshell/plugins/nikos.artcraft/lib/artcraft.mjs` | carry `updatable`; `canUpgrade`/`rowState` use it |
| `…/lib/artcraft.test.mjs` | flake rows without the flag stay manual; with it they are update targets |
| `…/ArtcraftPanel.qml` | header comment + footer copy |
| `~/.config/quickshell/bar/CLAUDE.md` | ArtCraft paragraph no longer says check-only |

## Steps

#### 1. `updatable` reaches status.json
- [x] `artcraft-check.sh` computes `updatable` per row (appimage ⇒ true, flake ⇒ versions.json
  value, default false) and writes it into both row-construction paths; versions.json mddog row
  gets `"input": "mddog"`, `"updatable": true`.
- verify: `bash home/artcraft/scripts/artcraft-check.sh` with the live env writes a status.json
  whose mddog row has `"updatable": true`.
  — 2026-12-07: status.json mddog row `{kind:flake, updatable:true, installed:1.11.0,
  latest:1.12.0, state:outdated}`; the three appimage rows carry `updatable:true` too.

#### 2. `flakeRoot` option
- [x] `home/artcraft/default.nix` gains `flakeRoot` (str, default `""`), env
  `ARTCRAFT_FLAKE_ROOT`; `home/default.nix` sets it to `/home/nikos/.omni-nix`.
- verify: `nix flake check` (after step 5's staging) evaluates with no new warnings.
  — 2026-12-07: `nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"`
  → `all checks passed!`, no warnings, flake output evaluated.

#### 3. `artcraft-upgrade` bumps flake pins
- [x] flake rows selectable; rewrite the single `github:<repo>/<tag>` URL, `nix flake update
  <input>`, stage `flake.nix`+`flake.lock`; on any failure restore both files and re-stage.
- verify: run the script against a throwaway PATH whose `sudo`/switch shim exits 0 — it rewrites
  the tag to the latest release, the lock follows, both files are staged, fake switch called.
  — 2026-12-07: `v1.11.0 → v1.12.0` on `github:qu8n/mddog`, lock `4e5a447f → 2ad058fe`
  (2026-12-06), both staged, fake switch reached, exit 0. Failure path proven with a
  failing switch on a scratch flake root: both files byte-identical to their pre-run copies,
  progress.json `error: rebuild failed — flake pin restored`.

#### 4. Velocity plugin honours `updatable`
- [x] `normalizeApp` carries the flag (flake without it ⇒ false, appimage ⇒ true); `canUpgrade`
  returns it; `rowState` returns "update" for any outdated upgradeable row; panel/CLAUDE.md copy.
- verify: `node plugins/nikos.artcraft/lib/artcraft.test.mjs` passes; `bash bin/velocity-plugin.test.mjs`
  if that is the plugin-manifest gate.
  — 2026-12-07: `artcraft.test: 12 passed` (new "a row is an update target only when it is marked
  updatable" test), `velocity-plugin.test: 7 passed`, `./bin/velocity-plugin validate
  plugins/nikos.artcraft` → valid.

#### 5. Bump mddog to v1.12.0 through the new path, then gate
- [x] tag + lock bumped and staged; `nix flake check` passes; toplevel build with the velocity
  override passes; closure diff compared with `/run/current-system`.
- verify: `all checks passed!`; build exit 0; mddog 1.12.0 in the closure.
  — 2026-12-07: `nix flake check … → all checks passed!`; `nix build … .#nixosConfigurations.nixos-btw.config.system.build.toplevel`
  exit 0 (mddog's checkPhase ran 2m48s with the existing overrides — no new skip needed),
  `nix path-info -r` closure contains `/nix/store/zvcvb89…-mddog-1.12.0`; diff vs
  `/run/current-system` is `mddog-1.11.0` removed, `mddog-1.12.0` added, plus the rebuilt
  artcraft-check/artcraft-upgrade scripts and HM generation churn only.

#### 6. Reviewer
- [x] `reviewer` on both diffs (`~/.omni-nix` and `~/.config/quickshell`).
  — 2026-12-07: three findings, all fixed and re-proved:
  (a) the post-rewrite check grepped for the *old* tag, which false-fails when it is a string
  prefix of the new one (`v0.9 → v0.9.1`) — it now re-reads the tag and compares it;
  (b) only `fail_all` restored the pin, so an interrupted run (SIGTERM) left the bump staged —
  an `EXIT` trap now restores it;
  (c) the curl-failure error row in `artcraft-check.sh` omitted `updatable` — added.
  Proof on a stubbed harness (`/tmp/opencode/mddog-auto/t2/proof.sh`): normal bump
  `v1.11.0 → v1.12.0` exit 0, prefix bump `v0.9 → v0.9.1` exit 0, failing switch restores and
  exits 1, SIGTERM during `nix flake update` restores (exit 143) — 4/4 PASS. Rebuilt after the
  fix: toplevel exit 0, closure diff unchanged (mddog 1.12.0 + the rebuilt scripts only).

## After the plan (user)
- `omni-apply` (staged flake.nix/lock + versions.json still unstaged), then commit both repos.
- `systemctl --user restart` is not needed; the bar picks up the new plugin files on reload.

---

# PLAN — global vibe-coding skills and rules (`nixos-btw`)

Status: **built and gated, awaiting `omni-apply` + the closing ledger commit** (2026-12-08).
Date: 2026-12-08
Session scope: make opencode follow the ten vibe-coding guidelines in every
project by building only what is missing. Chosen with the user: the new skills
go to `configs/claude-skills/` (Claude Code and opencode), the spec, bug and
edge-case pieces are added to `plan-first`, `prompts/plan.txt` and `verify-work`,
and the always-on rules go to `configs/opencode/AGENTS.md`.

## Open questions
- Requirements: none open. The three decisions were answered by the user on
  2026-12-08 — location `configs/claude-skills/`, extend the existing texts,
  always-on rules in `AGENTS.md`: all yes.
- Skill names are proposals: `git-checkpoint`, `security-basics`, `three-strikes`.
  No installed skill has these IDs (checked against `~/.config/opencode/skills`,
  `~/.claude/skills`, `~/.agents/skills`). The ID is the directory name; rename
  before the build if wanted.
- Not confirmed during planning, because plan mode allows only `rg`, `ls` and
  read-only `git`:
  - that the closure's Home-Manager path is named `…-home-manager-files` and
    holds `.claude/skills/<name>` — from memory. Step 10 finds the real path with
    `rg 'home-manager'` instead of assuming the name. Confirmed 2026-12-08
    in step 10: the path is `…-home-manager-files` and holds
    `.claude/skills/<name>`.
  - that a new opencode session lists the skills — only the user can see that,
    after `omni-apply` (last section).

## Goal
Every opencode session, in any project, is covered by the ten guidelines from
the task. Small steps (2) and context (6) are already covered by installed
skills, and reading code (3) and architecture (10) are mostly human skills, so
this plan adds only the gaps: guidelines 5, 8 and 9 as three skills, the
missing spec, bug-report and edge-case pieces in the existing planning and
verification text, and three always-on rules in `AGENTS.md`. Nothing else
changes: no `opencode.json` change, no new dependency, no new flake input.

## Background
- 2026-12-08 survey: 36 skills already load globally. Guideline 1 is mostly
  covered by `plan-first`, 4 by `investigate-first`, 7 by `verify-work`; 5, 8
  and 9 have no skill.
- A skill acts only when the model loads it (opencode docs, Skills) — that is
  why the always-on rules go to `AGENTS.md`. opencode loads
  `~/.config/opencode/AGENTS.md` in every project, then the project's own
  `AGENTS.md` files, combined without conflict resolution
  (opencode.ai/docs/instructions, checked 2026-12-08).
- opencode's `plan` agent follows `prompts/plan.txt` and is not told to load
  `plan-first`, so the spec bullet goes into both.
- Cost: about 80 tokens per added skill description in every session (3 new,
  roughly 240, my estimate) plus the `AGENTS.md` lines. That is the price of
  the always-on layer; nothing is removed.

## Constraints
- The new skills are global and tool-agnostic: no repo-specific path in them.
  Machine specifics stay where they are (`verify-work`, `plan-first`).
- No duplicate of an installed skill: message format stays with
  `caveman-commit`, diagnosis with `investigate-first`; the new skills point to
  them by name. Both are in `~/.agents/skills`, not deployed by this flake.
- Text only: each new skill is a `SKILL.md` with no scripts, so the per-skill-dir
  `home.file` deploy in `claude.nix` stays as it is.
- Each new skill is at most 45 lines; `AGENTS.md` gains bullets and loses no
  line.
- Index precondition: four staged files from other work are in the index —
  `flake.lock`, `flake.nix` (mddog v1.13.0), `modules/apps/junos-mcp/default.nix`,
  `modules/apps/junos-mcp/server.py`. The gate evaluates and reviews whatever is
  staged. Before the build: commit them, unstage them, or accept that the
  closure diff (step 11) and the reviewed diff (step 12) include them.
  Accepted; the user then committed them as `b3cea81` on 2026-12-08, together
  with this plan's files; the review fixes became `c692a9f`, same day.

## Files to touch
| File | Change |
|---|---|
| `configs/claude-skills/git-checkpoint/SKILL.md` | new — guideline 5 |
| `configs/claude-skills/security-basics/SKILL.md` | new — guideline 8 |
| `configs/claude-skills/three-strikes/SKILL.md` | new — guideline 9 |
| `modules/apps/claude.nix` | three `home.file` entries, one per new skill |
| `configs/claude-skills/plan-first/SKILL.md` | inputs/outputs + example; the bug format |
| `configs/opencode/prompts/plan.txt` | the same bullet for the `plan` agent |
| `configs/claude-skills/verify-work/SKILL.md` | new section "Edge cases and tests" |
| `configs/opencode/AGENTS.md` | four Rules bullets: revert point, security, three failures, skill pointer |
| `PLAN.md` | this section |

## Conventions
Copied from existing code in this repo; nothing invented.

1. **Skill file** — `configs/claude-skills/<kebab-name>/SKILL.md`. The frontmatter
   has exactly two keys: `name:`, equal to the directory name, and a one-line
   `description:` of two sentences — what it does, then "Use <triggers>" — with
   no `: ` inside the value (both tools parse it as YAML). Body: `# Title`, one
   line stating the promise, short `##` sections, imperative numbered or
   bulleted rules. Existing sizes: 28–84 lines. Sources: `plan-first`,
   `verify-work`, `token-hygiene` in that directory. No skill with scripts
   exists here, and none is added.
2. **Deploy** — `modules/apps/claude.nix`: one line per skill inside the
   existing `home.file` set,
   `".claude/skills/<name>".source = ../../configs/claude-skills/<name>;`,
   directly below the `token-hygiene` entry (line 35). The comment above
   (lines 27–31) already explains why the deploy is per skill dir.
3. **Nix comments** — comments say why; behaviour changes carry a date (see the
   dated notes in `modules/apps/opencode.nix`). This plan adds no option and
   changes no behaviour, so it adds no comment.
4. **Prompt and rules text** — `prompts/plan.txt` and `AGENTS.md` are plain text
   wrapped at about 78 columns; `AGENTS.md` bullets start with a verb ("Never
   invent…", "Prefer…", "Do not add…"). New lines take that voice; existing
   lines are not reflowed.
5. **Plan template** — in `plan-first`, template sections are `##` headings
   inside the fenced block, each with one line of description.
6. **Gate** — `CLAUDE.md` → "The check", steps 1–5, with the velocity override
   on every nix command.
7. **Error handling** — a skill file is static text with no runtime failure;
   its checks are structural (the `rg` lines) and discovery after apply (user).
   A wrong `source` path in `claude.nix` fails evaluation, which step 4 catches.
   No other error-handling pattern applies.

The `rg` checks below were run in the planning session on `plan-first` and
`verify-work` and printed `1:---`, `2` and `84` as expected.

## Steps
Steps 1–8 change files; steps 9–12 are the gate. Steps 5–8 change prose that
evaluation cannot see, so their verify is the `rg` / `git diff` line and the
gate runs once after them.

#### 1. `git-checkpoint` skill
- [x] 1 Create `configs/claude-skills/git-checkpoint/SKILL.md`.
  Frontmatter: `name: git-checkpoint` and
  `description: Keep a clean revert point before and during AI changes. Use at the start of a task, before a multi-file or risky change, and when a change went wrong and must be undone.`
  The body covers: (a) before the first edit, `git status --short` — unrelated
  changes are not mixed in, ask the user to commit or stash them first, and
  note the base commit (`git log --oneline -1`) as the revert point; (b) one
  logical change per commit, files added by path, never `git add -A` or
  `git add .` unchecked; (c) a commit follows each verified step, not one dump
  at the end — but only when the user asked for commits, otherwise propose the
  message and file list, and never push unasked; (d) when a change goes wrong,
  step back to the revert point (`git restore <paths>`, `git stash`) instead of
  patching forward, and the destructive forms (`git reset --hard`, `git clean`,
  force-push) need explicit approval; (e) the message format is the project's
  convention — here `caveman-commit` — referenced, not repeated.
  - verify: `rg -n -m1 '^---$' configs/claude-skills/git-checkpoint/SKILL.md` prints `1:---`; `rg -c -e '^name: git-checkpoint$' -e '^description: [^:]+\. Use ' configs/claude-skills/git-checkpoint/SKILL.md` prints `2`; `rg -c '^' configs/claude-skills/git-checkpoint/SKILL.md` prints at most `45`.
  — 2026-12-08: `1:---`, `2`, `39` lines. Changed after the reviewer, same
  day: `git restore <paths>` drops uncommitted edits for good, so rule 8 now
  names `git stash` as the way that keeps them and rule 9 gates
  `git restore <paths>` with the other destructive forms. A deliberate
  change to (d), which lists it as an ordinary step-back tool. Re-checked:
  `1:---`, `2`, `40` lines.

#### 2. `security-basics` skill
- [x] 2 Create `configs/claude-skills/security-basics/SKILL.md`.
  Frontmatter: `name: security-basics` and
  `description: Keep secrets, unvalidated input and unvetted dependencies out of the change. Use when touching auth, config, env files, user input, network calls or dependencies, and before a commit that adds any of them.`
  The body covers: (a) secrets — no key, token or password in code, config,
  examples, tests or logs; they come from the environment or the project's
  secret store; a leaked key is rotated, not only deleted; (b) input —
  validated at every trust boundary (CLI arguments, requests, files, env) for
  type, range, length and path; queries and commands are parameterized, never
  interpolated; (c) auth — the check sits on the server side of every route and
  job, default deny, the platform's hashing and comparison helpers; (d)
  dependencies — added only when the task needs one and after asking; source,
  maintenance and license checked; pinned; (e) before committing — the staged
  diff is scanned for key-shaped strings, new dependencies are listed, and the
  report names which inputs are validated and which are not.
  - verify: the same three `rg` lines with `security-basics` in place of `git-checkpoint` → `1:---`, `2`, at most `45`.
  — 2026-12-08: `1:---`, `2`, `43` lines.

#### 3. `three-strikes` skill
- [x] 3 Create `configs/claude-skills/three-strikes/SKILL.md`.
  Frontmatter: `name: three-strikes` and
  `description: Stop retrying a fix that keeps failing and change the approach. Use when the same fix has failed three times, when a loop repeats the same step, or when attempts grow instead of converging.`
  The body covers: (a) attempts are counted per problem, not per session — three
  failures of the same fix mean stop; (b) on the third, restore the last good
  state (`git-checkpoint`) and put no fourth patch on top; (c) diagnose before
  retrying — re-read the exact error, reproduce with the smallest input, find
  the assumption every attempt shared, write the failing test first
  (`investigate-first`); (d) change the approach — simplify, split, isolate in
  a scratch script, or do that part by hand; (e) if still stuck, hand back a
  report: each attempt with its exact error, steps to reproduce, expected vs
  actual, the suspicion, and the options with their trade-offs.
  - verify: the same three `rg` lines with `three-strikes` → `1:---`, `2`, at most `45`.
  — 2026-12-08: `1:---`, `2`, `42` lines. Own review, same day: rule 7 now
  says `investigate-first` has the method for finding the cause — it does not
  cover writing tests. Re-checked: `1:---`, `2`, `43` lines.

#### 4. Deploy wiring and evaluation
- [x] 4 In `modules/apps/claude.nix`, directly below the `token-hygiene` entry
  (line 35), add three lines of the same shape —
  `".claude/skills/git-checkpoint".source = ../../configs/claude-skills/git-checkpoint;`
  and the two others. The comment above stays. Then gate steps 1–2:
  `git -C ~/.omni-nix add configs/claude-skills/git-checkpoint configs/claude-skills/security-basics configs/claude-skills/three-strikes modules/apps/claude.nix`,
  then from the repo root
  `nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"`.
  - verify: `git diff --cached --numstat -- modules/apps/claude.nix` shows `3` added and `0` removed; the flake check ends with `all checks passed!` (a wrong `source` path fails here).
  — 2026-12-08: `git diff --cached --numstat` → `3 0`; `nix flake check …` →
  `all checks passed!`.

#### 5. `plan-first`: inputs, outputs, example, bug format
- [x] 5 In `configs/claude-skills/plan-first/SKILL.md`, two additions, nothing
  removed. (a) In "### 1. Clarify acceptance criteria (if missing)", after the
  "Any constraints" bullet (line 24), the bullet
  `Inputs and outputs, and one example of the wanted behaviour — for a bug: steps to reproduce, the exact error, expected vs actual`
  (wrapped like its neighbours). (b) In the plan template, between `One sentence.`
  (line 40) and `## Acceptance criteria`, the section `## Inputs / outputs and an
  example` with the line
  `What goes in, what comes out; one concrete example of the wanted behaviour. For a bug: steps to reproduce, the exact error, expected vs actual.`
  (wrapped, followed by a blank line).
  - verify: `rg -c 'expected vs actual' configs/claude-skills/plan-first/SKILL.md` prints `2`; `git diff --numstat -- configs/claude-skills/plan-first/SKILL.md` shows `0` removed.
  — 2026-12-08: `rg -c 'expected vs actual'` → `2`; numstat `6 0`.

#### 6. `plan.txt`: the same bullet for the `plan` agent
- [x] 6 In `configs/opencode/prompts/plan.txt`, after the line
  `- Goal, Constraints, Files to touch` (line 11), the bullet
  `Inputs / outputs and one example of the wanted behaviour — for a bug: steps to reproduce, the exact error, expected vs actual`
  (indented and wrapped like its neighbours).
  - verify: `rg -n 'Inputs / outputs' configs/opencode/prompts/plan.txt` prints line 12; `git diff --numstat -- configs/opencode/prompts/plan.txt` shows `0` removed.
  — 2026-12-08: `rg -n 'Inputs / outputs'` → line `12`; numstat `2 0`.
  Reviewer, same day: the two lines carried one leading space too many; they
  now sit at 3 and 5 like their neighbours. `rg -n '^   - '` → lines 10, 11,
  12, 14, 17.

#### 7. `verify-work`: edge cases and tests
- [x] 7 In `configs/claude-skills/verify-work/SKILL.md`, after the existing blank
  line below the loop (line 17) and before `## Verification commands for this
  system`, add the section `## Edge cases and tests` with three bullets — past
  the happy path: empty, missing, malformed and boundary input, the second run,
  the unprivileged user; for a critical path with no test, write or request the
  smallest test that would have caught the bug, before claiming done; for a
  fix, reproduce the failure first and prove the fix with the same repro.
  - verify: `rg -n '^## Edge cases and tests$' configs/claude-skills/verify-work/SKILL.md` prints `18:## Edge cases and tests`; `git diff --numstat -- configs/claude-skills/verify-work/SKILL.md` shows `0` removed; `rg -c -e '^name: verify-work$' -e '^description: [^:]+\. Use ' configs/claude-skills/verify-work/SKILL.md` still prints `2`.
  — 2026-12-08: `18:## Edge cases and tests`; numstat `8 0`; frontmatter check still `2`.

#### 8. `AGENTS.md`: the always-on rules
- [x] 8 At the end of `## Rules` in `configs/opencode/AGENTS.md`, four bullets,
  no existing line changed, wrapped to the file's columns:
  - `Keep a revert point: commit or stash before a significant AI change, and commit each verified step instead of one dump at the end. The commit is the user's unless they asked for commits.`
  - `No hardcoded keys; secrets come from the environment or the project's secret store. Validate input where it enters (arguments, requests, files); check a dependency's source, maintenance and license before adding it.`
  - `If the same fix fails three times, stop: return to the last good state, simplify the problem, or write that part by hand — never a fourth attempt.`
  - `The git-checkpoint, security-basics and three-strikes skills hold the procedures.`
  - verify: `git diff --numstat -- configs/opencode/AGENTS.md` shows `0` removed; `rg -c '^- ' configs/opencode/AGENTS.md` prints `16` (was `12`).
  — 2026-12-08: numstat `10 0`; `rg -c '^- '` → `16`. Reviewer, same day:
  three of the four bullets did not start with a verb, as Conventions 4
  requires — step 8's text and Conventions 4 disagreed. Only the opening
  words changed; the meaning did not: "No hardcoded keys;" is now "Never
  hardcode keys:", "If the same fix fails three times, stop:" is "Stop when
  the same fix fails three times:", and "The … skills hold the procedures."
  is "Use the … skills for the procedures.". Still numstat `10 0`, `16`.

#### 9. Gate 1–2: stage everything, flake check
- [x] 9 `git -C ~/.omni-nix add configs/claude-skills configs/opencode/AGENTS.md configs/opencode/prompts/plan.txt modules/apps/claude.nix PLAN.md`, then the flake check as in step 4.
  - verify: `git status --short` shows every file of this plan staged (`A ` or `M ` first, nothing in the second column); the check ends with `all checks passed!`.
  — 2026-12-08: nine files of this plan staged (`M ` / `A `, second column empty);
  `nix flake check …` → `all checks passed!`.

#### 10. Gate 3: toplevel build
- [x] 10 `mkdir -p /tmp/opencode/vibe-skills && nix build --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1" .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/vibe-skills/result`
  - verify: exit 0, and the skills are in the built tree without switching: `nix path-info -r /tmp/opencode/vibe-skills/result | rg 'home-manager'` gives the Home-Manager path (expected `…-home-manager-files`, see Open questions); `ls <that path>/.claude/skills` lists six names (`plan-first`, `verify-work`, `token-hygiene` and the three new); `cmp <that path>/.claude/skills/git-checkpoint/SKILL.md configs/claude-skills/git-checkpoint/SKILL.md` prints nothing.
  — 2026-12-08: build exit 0 — eight derivations: `home-manager-files`, `hm-putter.json`, `home-manager-generation`, `unit-home-manager-nikos.service`, `system-units`, `etc`, `activate`, `nixos-system-nixos-btw-26.11.20261203.dd3cfca`; the Home-Manager path is `…-home-manager-files` (first open question closed); `ls` lists the six names; `cmp` of all six `SKILL.md`, `AGENTS.md` and `prompts/plan.txt` against the sources: identical. Rebuilt after the review fixes, same day: exit 0, the same eight derivations, Home-Manager path `ykd06fhj…-home-manager-files`; `cmp` identical for all eight files.

#### 11. Gate 4: closure diff
- [x] 11 `cd /tmp/opencode/vibe-skills && nix path-info -r /tmp/opencode/vibe-skills/result | sort > new && nix path-info -r /run/current-system | sort > old`, then `comm -13 old new` (added) and `comm -23 old new` (removed).
  - verify: added is the new Home-Manager files path and removed the old one — nothing else from this plan. If the foreign staging (see Constraints) is still there, the mddog 1.13.0 and junos-mcp paths appear too; they are not from this plan.
  — 2026-12-08: 19 added, 16 removed (new 2468 paths, old 2465). From this plan:
  added `hm_gitcheckpoint`, `hm_securitybasics`, `hm_threestrikes` and the new
  `home-manager-files`; removed the old hashes of `hm_planfirst`,
  `hm_verifywork`, `hm_AGENTS.md`, `hm_plan.txt` and the old
  `home-manager-files`. Everything else is Home-Manager churn
  (`home-manager-path`, `home-manager-generation`, `user-environment`, the
  user unit, `system-units`, `etc`, `hm-putter.json`, the system) plus
  `hm_hmfontconfigfonts.xml`, whose only diff is the embedded
  `home-manager-path`. Foreign: `junos-mcp` and `junos-mcp-server.py` (the
  staged junos work). mddog: one path in both closures, no difference.
  Re-run after the review fixes: 19 added, 16 removed again, the same names.

#### 12. Gate 5: reviewer
- [x] 12 `reviewer` on the staged diff — `git -C ~/.omni-nix diff --cached`, or path-limited (`-- configs modules/apps/claude.nix PLAN.md`) when the foreign staging is still there.
  - verify: real findings are fixed and re-reviewed; the run ends with "No issues found." or the accepted findings are written here.
  — 2026-12-08: first run on the path-limited diff, while the other staged
  work was still in the index: three findings, all fixed the same day —
  `git-checkpoint` rules 8–9 (`git restore <paths>` now gated, see step 1);
  `plan.txt` lines 12–13 indented like their neighbours (step 6); three
  `AGENTS.md` bullets start with a verb (step 8). One own finding fixed with
  them: `three-strikes` rule 7 (step 3). Gates 1–4 re-run on the fixed
  files: `all checks passed!`, build exit 0, `cmp` identical ×8, closure 19
  added / 16 removed. Re-review on the full staged diff (the other work was
  committed by then): "No issues found."

## After the plan (user)
- [ ] `omni-apply`.
- [ ] Confirm the deploy: `ls -la ~/.claude/skills | rg 'git-checkpoint|security-basics|three-strikes'` shows three links into `/nix/store`; `cmp ~/.config/opencode/AGENTS.md ~/.omni-nix/configs/opencode/AGENTS.md` prints nothing; `rg -n 'three times' ~/.config/opencode/AGENTS.md` prints the new rule.
- [ ] Start a new opencode session in any project: the three skills are in its skill list.
- [ ] No `.backup` files are expected (the paths are new); remove any that appeared under `~/.claude/skills/` after checking them.
- [x] Commit this plan's files; commit whatever was staged from other work
  separately. — Done by the user 2026-12-08 as `b3cea81`, in one commit.
- [ ] Commit the closing ledger lines (step 12, Status) after `omni-apply`;
  the review fixes were committed as `c692a9f` on 2026-12-08.
- [ ] Move this section to `docs/plan-archive.md` when done.

---

# PLAN — remove mddog (`nixos-btw`)

Status: **built and gated, awaiting `omni-apply` + the commit** (2026-12-19).
Date: 2026-12-19
Session scope: remove the mddog flake input, module and package together with
its `versions.json` row (which is what put it in the bar's SOFTWARE popup),
and drop every live reference to it. The plan was proposed with `plan-first`
in the build session and approved by the user on 2026-12-19. Revert point:
`fc9396e`, clean tree on `main`.

## Goal
Remove mddog from the system, the flake and the SOFTWARE popup, and drop every
live reference to it.

## Background (2026-12-19)
- HEAD `fc9396e` is titled "mddog removed", but its diff only bumps
  rust-anything v6.1.0 → v6.3.0. mddog was still declared (`flake.nix`,
  `flake.lock`, `modules/apps/mddog.nix`, `home/default.nix`, the
  `versions.json` row) and installed (`mddog-1.16.0` in `/run/current-system`,
  binary `mdd`).
- The bar needs no change: the SOFTWARE popup has no mddog code. Its rows come
  from `~/.local/state/artcraft/status.json`, which `artcraft-check` rewrites
  from scratch every 30 min from the live `home/artcraft/versions.json`
  (`versionsPath`). The mddog row there is what lists it under FLAKE-PINNED.
- The velocity repo has no `mddog` / `mdd` reference and holds uncommitted
  user work, so it is not touched.

## Inputs / outputs and an example
- Now: tree clean at `fc9396e`, `mdd` 1.16.0 installed, and the popup lists
  mddog under FLAKE-PINNED (2) as outdated (1.18.0 is out).
- After: no mddog input, module, package or popup row.
- Example: after `omni-apply`, `command -v mdd` prints nothing and the popup
  shows FLAKE-PINNED (1) with rust-anything only.

## Acceptance criteria
- [x] M1 `flake.lock` loses exactly three things: the `mddog` node, the
  `nixpkgs-26_05-darwin` node (only mddog used it) and the root's `"mddog"`
  entry.
  — 2026-12-19: `nix flake lock` named exactly those three removals; the
  lock diff is 39 deletions and no insertion.
- [x] M2 `nix flake check` ends with `all checks passed!` and the toplevel
  build exits 0.
  — 2026-12-19: after steps 2 and 3 alike — `all checks passed!`, build
  exit 0.
- [x] M3 The closure diff against `/run/current-system` lists `mddog-1.16.0`
  as removed and nothing unrelated as added.
  — 2026-12-19: removed includes `mddog-1.16.0` (plus `fonts.conf` and
  `stix-two-2.13`, reachable only through it); every added path is a
  rebuilt Home-Manager/system path or a file of this plan (steps 2 and 3).
- [x] M4 `grep -rIil mddog ~/.omni-nix --exclude-dir=.git` lists only
  `PLAN.md` and `docs/plan-archive.md`, and `grep -rIiw mdd` over the same
  adds nothing.
  — 2026-12-19: exactly those two files; the `mdd` hits outside the
  archive are all in this section.
- [x] M5 The `reviewer` subagent finds no problem in the staged diff.
  — 2026-12-19: "No issues found." on the first pass plus one nit (the
  CLAUDE.md import list), applied; the re-check found no regressions.

## Files to touch
| File | Change |
|---|---|
| `modules/apps/mddog.nix` | Delete. |
| `home/default.nix` | Drop the import on line 26. |
| `flake.nix` | Drop the MDDOG block (lines 72–88) and reword the three comments that cite mddog as the example (lines 92, 101, 109). |
| `flake.lock` | Regenerated, as in M1. |
| `home/artcraft/versions.json` | Drop the `mddog` row. |
| `home/artcraft/default.nix` | Two comments name rust-anything as the `"kind": "flake"` example instead. |
| `home/artcraft/scripts/artcraft-check.sh` | Line 14 likewise; the `mdd --version` comment on line 70 becomes generic. |
| `home/artcraft/scripts/artcraft-upgrade.sh` | Line 13 likewise. |
| `modules/apps/essentials.nix` | The `glow` comment loses its mddog pointer. |
| `modules/apps/rust-anything.nix` | The header loses "matching modules/apps/mddog.nix". |
| `CLAUDE.md` | Lines 67 and 110 reworded; the `mddog.nix` table row (line 83) deleted. |
| `configs/opencode/CONFIGURATION.md` | Line 154 lists `rust-anything` only. |
| `configs/opencode/skills/diagrams/SKILL.md` | Line 11 drops "Ghostty viewing via `mddog`". |
| `PLAN.md` | This section; ledger row A6 ("The real `status.json` has the mddog row") dropped, since it can no longer be checked. |

## Steps
#### 1. Ledger
- [x] 1 Append this plan to `PLAN.md` and remove ledger row A6.
  - verify: stage, then the flake check ends with `all checks passed!`.
  — 2026-12-19: `PLAN.md` staged (`M `, second column empty); `nix flake
  check …` → `all checks passed!`.
#### 2. Remove the package and the popup row
- [x] 2 Delete the module, the import, the flake input and the
  `versions.json` row; fix the three `flake.nix` comments; run plain
  `nix flake lock` (without the velocity override).
  - verify: the full check from `CLAUDE.md` (stage, flake check, toplevel
    build to `/tmp/opencode/mddog-remove/result`, closure diff), plus the
    lock diff (M1).
  — 2026-12-19: `git rm` + staged (`D ` / `M `, second column empty).
  `nix flake lock` (plain) named exactly three removals: `mddog`,
  `mddog/nixpkgs`, `mddog/nixpkgs-26_05-darwin`; the lock diff is 39
  deletions and no insertion (M1). `nix flake check …` → `all checks
  passed!`; build exit 0 (six Home-Manager/system derivations). Closure:
  10 added, all Home-Manager/system paths; 13 removed — their old hashes
  plus `mddog-1.16.0` and two paths reachable only through it (`nix
  why-depends` on the old system: home-manager-path → mddog-1.16.0 →
  `fonts.conf` → `stix-two-2.13`).
#### 3. Clean the remaining references
- [x] 3 The other eight files in the table.
  - verify: the same full check; the closure diff shows only the rebuilt
    `artcraft-check`/`artcraft-upgrade` scripts and Home-Manager paths.
  — 2026-12-19: all nine files staged (`M `, second column empty).
  `nix flake check …` → `all checks passed!`; build exit 0 (15 derivations:
  the two scripts, `artcraft-check.service`, Home-Manager and system
  paths). Closure vs the running system: 15 added — `artcraft-check`,
  `artcraft-upgrade`, `artcraft-check.service`, `hm_CONFIGURATION.md`,
  `hm_SKILL.md` and the 10 Home-Manager/system paths; 18 removed — their
  old hashes plus `mddog-1.16.0`, `fonts.conf`, `stix-two-2.13`. No mddog
  path in the new closure. End to end, in a scratch `XDG_STATE_HOME`: the
  built `artcraft-check` reading the live `versions.json` writes
  `apps` = photocraft, vectorcraft, pdfcraft, rust-anything, `outdated`
  = [], `errors` = 0 — no mddog row. The live `status.json` was not
  touched; the timer picks the change up on its next run.
#### 4. Review
- [x] 4 Both reference greps (M4), then the `reviewer` subagent on
  `git diff --cached` (M5).
  — 2026-12-19: greps as under M4. Reviewer on `git diff --cached`
  (14 files): "No issues found." + one nit, applied and staged (the
  CLAUDE.md wiring-hub list now also names `rust-anything.nix` and
  `diagrams.nix`, as `home/default.nix` imports them). The re-check
  confirmed the fix: no regressions. A final `nix flake check` on this
  exact tree ended with `all checks passed!`.

## Tests / verification
Evaluation only, no sudo: steps 1–4 of the check in `CLAUDE.md` after each
Nix step, with the velocity override on every nix command. `omni-apply` and
the commits are the user's.

## Out of scope
- `~/.config/quickshell` (velocity): it has no mddog or `mdd` reference, and
  it holds the user's uncommitted work.
- Historical plan text in `PLAN.md` and `docs/plan-archive.md` stays
  verbatim, including the "first mddog plan" pointer in ledger row F7.
- The pushed commit message `fc9396e "mddog removed"` stays as it is.
- `glow` stays installed.

## Risks / open questions
- `nix flake lock` could move another input if the lock is out of step with
  `flake.nix`. The lock diff catches that; then restore `flake.lock` and
  stop. The fallback is to delete the three JSON pieces by hand.
- Once step 2 edits `versions.json`, the next timer run drops the row from
  the popup, possibly before `omni-apply`. `mdd` stays installed until the
  switch. `systemctl --user start artcraft-check` runs the check immediately.
- 2026-12-19, after the review: `~/.local/state/artcraft/progress.json` still
  held that morning's failed mddog-upgrade record, and `errorText()` keeps
  showing such an error while the app it names has no row, so the pill would
  have stayed "failed". Overwritten by hand with the tool's idle record (not
  running, no error, no apps); the old file is kept in
  `/tmp/opencode/mddog-remove/progress.json.old`.
- The velocity working tree is dirty, so the check also evaluates the user's
  in-progress bar changes. A failure there is not from this plan.

## After the plan (user)
- [ ] `omni-apply`.
- [ ] `command -v mdd` prints nothing; the SOFTWARE popup shows no mddog row
  (FLAKE-PINNED (1), rust-anything only).
- [ ] Commit this plan's files.
- [ ] Move this section to `docs/plan-archive.md` when done.
---

# PLAN — nvim as the default Markdown reader (`nixos-btw`)

Status: **built and gated, awaiting `omni-apply` + the commit** (2026-12-19).
Date: 2026-12-19
Session scope: make a double-click on a Markdown file in Thunar open it in nvim.
One file, `modules/apps/file-manager.nix`: a desktop entry that starts nvim
inside ghostty, plus the Markdown mime defaults.

## Goal
Opening a `.md` file from the file manager opens it in nvim. Today the launch
fails.

## Background (2026-12-19)
After mddog was removed, `xdg-mime query default text/markdown` prints nothing.
GIO still names `nvim.desktop` as the default, as a fallback: Markdown is a
subtype of plain text and nvim is the only app registered for it. That entry
ships with neovim and has `Terminal=true`, and GLib starts terminal entries
only through a fixed list of emulators (xterm, gnome-terminal, konsole,
xfce4-terminal, ...), none of which is installed and none of which is ghostty.
Proof, the call Thunar makes:
`gio launch …/nvim.desktop probe.md` → `Unable to find terminal required for
application`. `xdg-open probe.md` tries browsers and opens nothing. In a
terminal `nvim file.md` works, and `EDITOR`, `VISUAL` and git's `core.editor`
are nvim.

## Acceptance criteria
- [x] N1 The built system has a desktop entry that is not a terminal app, starts
  nvim inside ghostty, and is the default for `text/markdown`.
  — 2026-12-19: in the built system, sw/share/applications/nvim-markdown.desktop
  has Exec=…/ghostty-1.4.0/bin/ghostty -e nvim %F, no Terminal key, and
  etc/xdg/mimeapps.list lines 15–16 map both Markdown types to it (the 13
  xarchiver lines kept). With the built dirs, gio mime text/markdown names
  nvim-markdown.desktop as the default.
- [x] N2 Launching that entry the way Thunar does, `gio launch <entry> <file>`,
  starts nvim on the file: the failure above is gone.
  — 2026-12-19: gio launch …/nvim-markdown.desktop probe.md exited 0; the
  ghostty log shows "started subcommand path=nvim", the nixvim nvim ran on
  the file, and the window closed when that nvim was terminated.
- [x] N3 `nix flake check` ends with `all checks passed!`, the toplevel build
  exits 0, and the closure diff holds nothing unrelated.
  — 2026-12-19: nix flake check → all checks passed!, build exit 0. Closure
  diff: added = nvim-markdown.desktop plus the 12 rebuilt system paths (etc,
  system-path, the unit and trigger paths, mimeapps.list, the toplevel);
  removed = only their 12 old hashes.
- [x] N4 The `reviewer` subagent finds no problem in the staged diff.
  — 2026-12-19: reviewer verdict "No issues found." on the staged diff. Its
  notes confirm the five checks: the let-bound `nvimMarkdown` is safe inside
  `with pkgs;`, the comment is accurate, the 13 xarchiver keys are untouched,
  bare `nvim` resolves to the nixvim wrapper, the evidence lines match.

## Files to touch
- `modules/apps/file-manager.nix` — the entry and the two mime defaults.

## Steps
#### 1. Fix
- [x] 1 Add `nvimMarkdown`, a `pkgs.makeDesktopItem` with
  `exec = "${pkgs.ghostty}/bin/ghostty -e nvim %F"` and the mime types
  `text/markdown` and `text/x-markdown`, to the packages, and make both types
  default to `nvim-markdown.desktop`.
  - verify: N1–N3.
  — 2026-12-19: one staged change, modules/apps/file-manager.nix (+21). The
  evidence is under N1–N3.

#### 2. Review
- [x] 2 The `reviewer` subagent on `git diff --cached` (N4).
  - verify: N4.
  — 2026-12-19: "No issues found."; the final nix flake check on the staged
  tree also ended with `all checks passed!` (exit 0).

## Tests / verification
Evaluation only, no sudo: the check in `CLAUDE.md` with the velocity override,
the toplevel built to `/tmp/opencode/md-default/result`, then inside the
result: the entry file, the `mimeapps.list` lines, one `gio launch` of the new
entry (it opens a ghostty window; the builder closes the nvim it started), and
the closure diff against `/run/current-system`.

## Out of scope
- Plain-text files (`.txt`) fail the same way. Not asked, so not changed.
- `xdg-terminal-exec`, which would make every terminal app launchable: a new
  package, and its terminal lookup was not verified.
- The nvim config: it already renders Markdown (`render-markdown`, `marksman`).

## After the plan (user)
- [ ] `omni-apply`.
- [ ] Double-click a `.md` file in Thunar: it opens in nvim inside ghostty.
- [ ] Commit this plan's files.
- [ ] Move this section to `docs/plan-archive.md` when done.
---

# PLAN — opencode 2.6.6 through the upstream source pin (`nixos-btw`)

Status: **built and gated, awaiting `omni-apply` + the commit** (2026-12-20) — proposed with
`plan-first` in the build session on the heels of the read-only investigation below; the user
said "proceed — use your better judgment". The builder's steps stop before `omni-apply` and
the commit.
Date: 2026-12-20
Session scope: move the opencode source pin from tag v2.4.5 to v2.6.6. The pin and its
explanation live in four files — `flake.nix` (+ `flake.lock`), `modules/apps/opencode.nix`,
`CLAUDE.md`, `configs/opencode/CONFIGURATION.md`. No other input moves.
Revert point: `bac5866` ("Updated"), clean tree on `main`.

## Goal
`opencode --version` prints `v2.6.6+bd15a6c2` after `omni-apply` — built from upstream's v2.6.6
tag against the system's one nixpkgs — and every place that documents the pin says 2.6.6.

## Inputs / outputs and an example
In: upstream tag `v2.6.6` (commit `bd15a6c20e7fc1af357e209f5627f184e644c40c`, tagged
2026-12-20) and our locked nixpkgs (2026-12-17, bun 1.4.5).
Out: the same derivation shape as today, `opencode-2.6.6+bd15a6c2` from the tag's
`nix/node_modules.nix` + `nix/opencode.nix`, plus the four documents.
Example: `opencode --version` → today `opencode v2.4.5+891bb1ba`, after `omni-apply`
`opencode v2.6.6+bd15a6c2`. In the module, `rev = "891bb1ba"` with a hash this machine observed
becomes `rev = "bd15a6c2"` with the hash upstream pins in the tag's `nix/hashes.json`.

## Background (2026-12-20)
- 2.6.6 is in no nixpkgs branch. nixos-26.11 (our lock of 2026-12-17 and the channel head
  `278fc098` of 2026-12-19) ships 2.3.0; nixos-unstable and master 2.5.1; the PRs #603606
  (→ 2.6.5) and #603793 (→ 2.6.0) are open. "Drop the pin when the channel catches up" is not
  available, and dropping it today is a downgrade (2.4.5 → 2.3.0).
- The repo moved: `sst/opencode` → `anomalyco/opencode` (GitHub answers 301 to the old name).
- The tag's packaging since 2.4.5: `nix/hashes.json` is per platform now
  (`nodeModules.x86_64-linux = sha256-sEpEq1jjM71fbwWG5+zAj7if8V97k7hrPAZiTOAGBcA=`); both nix
  files keep their signatures; the build is `bun --bun ./script/build.ts --single --skip-install
  --skip-ripgrep --skip-web-ui` — headless, the Web UI is not embedded; the tag also ships
  `flake.nix` (`packages.<system>.opencode` wraps the same two files) and `nix/desktop.nix`.
- It builds here: the read-only probe `/tmp/opencode/opencode-266/probe.nix` (our locked
  nixpkgs, `rev = "bd15a6c2"`, the tag's own hash) built
  `/nix/store/d4hphsz0imv3b65n87d1pwx01pv0rw0n-opencode-2.6.6+bd15a6c2` (exit 0,
  versionCheckHook passed, `--version` → `opencode v2.6.6+bd15a6c2`, closure 290 MiB). The
  2.4.5-era override — an observed hash because the tag's pinned one did not reproduce — has
  nothing to carry over: upstream's hash reproduces on our bun 1.4.5.
- This user's data, 2.6.6 probe against the live 2.4.5 in an isolated HOME: the `opencode.json`
  schema file is byte-identical between the tags; `opencode mcp` on the live config prints the
  same output and exits 0 on both; the subcommand list is the same 18 on both. The session DB
  gains nine migrations (70 → 79), all additive (new tables and indexes, one guarded
  `ALTER TABLE automation ADD timeout`); the runner is id-based, so nothing re-runs.

## Acceptance criteria
- [x] O1 `flake.lock`'s `opencode` node is the v2.6.6 commit (`bd15a6c2…`, owner `anomalyco`),
  and no other node changed.
  — 2026-12-20: one hunk, inside the opencode node only.
- [x] O2 The built system holds `opencode-2.6.6+bd15a6c2` — the probe's store path
  `d4hphsz0…`, so the flake builds exactly what was probed.
  — 2026-12-20: the only opencode path in the closure is
  `/nix/store/d4hphsz0imv3b65n87d1pwx01pv0rw0n-opencode-2.6.6+bd15a6c2`; the built system's
  `etc/profiles/per-user/nikos/bin/opencode` resolves to it and prints
  `opencode v2.6.6+bd15a6c2`. No opencode derivation was built in the gate run — the store
  already held the probe's. (The node_modules derivation is a build input only, not a closure
  member; this line first said otherwise.)
- [x] O3 No live text still presents 2.4.5, `891bb1ba`, the observed hash or "does not
  reproduce" as the current state. `git grep -nE '891bb1ba|mdDpx06d|sst/opencode/v2\.4\.5' --
  . ':!PLAN.md' ':!docs'` prints nothing, and each of the four files names v2.6.6. Historical
  plan text stays verbatim.
  — 2026-12-20: after the re-lock the grep prints nothing; the remaining 2.4.5 / sst mentions
  in the four files are dated history lines.
- [x] O4 The gate: `nix flake check` ends with `all checks passed!`, the toplevel build exits 0,
  and the closure diff is the opencode derivations swapped (old removed, new added) plus the
  rebuilt system paths — nothing else.
  — 2026-12-20: check → `all checks passed!`, build exit 0. Closure diff 12 added / 12
  removed: opencode `2.4.5+891bb1ba` → `2.6.6+bd15a6c2`; `hm_CONFIGURATION.md` (the §3/§8 doc
  edit); and the paths that reference them — home-manager-files, home-manager-path,
  home-manager-generation, user-environment, etc, system-units, the home-manager-nikos unit,
  the toplevel, plus `hm-putter.json` (HM's file manifest, names home-manager-files) and
  `hm_hmfontconfigfonts.xml` (names home-manager-path). Nothing unrelated.
- [x] O5 The `reviewer` subagent finds no problem in the staged diff.
  — 2026-12-20: verdict "No blocking issues found." — lock, rev, hash, URL, the three doc
  sites, comments, scope, secrets and the plan format agree with the tag's source (read from
  the store) and with the diff. Two minor notes, both handled: the "Files to touch" row gave
  the pre-edit line numbers for the two flake.nix comments (now described by name); the
  revert point `bac5866` was confirmed by the builder before the first edit
  (`git log --oneline -1` → `bac5866 Updated`) — the reviewer's shell was denied.

## Files to touch
| File | Change |
|---|---|
| `flake.nix` | opencode URL → the v2.6.6 tag under the repo's new owner; the two comments re-dated and re-worded (the exception sentence in the nixpkgs comment, and the opencode input block) |
| `flake.lock` | `nix flake update opencode` — only the `opencode` node |
| `modules/apps/opencode.nix` | `rev = "bd15a6c2"`, the tag's x86_64-linux hash, header comment |
| `CLAUDE.md` | the "Live exception" sentence under Version pins & gotchas |
| `configs/opencode/CONFIGURATION.md` | §3 the two pin bullets, §8 the opencode row |
| `PLAN.md` | this section |

## Steps
#### 1. Plan
- [x] 1 Append this section to `PLAN.md`.
  - verify: stage it, then `nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"`
    ends with `all checks passed!`.
  — 2026-12-20: staged; `nix flake check` → `all checks passed!`.

#### 2. Bump
- [x] 2 `flake.nix` (URL + comments), `modules/apps/opencode.nix` (rev, hash, comment),
  `CLAUDE.md`, `configs/opencode/CONFIGURATION.md`.
  - verify: O3.
  — 2026-12-20: the O3 grep's only hit was `flake.lock`'s opencode node (step 3's job);
  the remaining 2.4.5 / sst mentions in the four files are dated history lines;
  v2.6.6 named in flake.nix (5), the module (4), CLAUDE.md (1),
  CONFIGURATION.md (3). `nix/hashes.json` of the tag re-read: the pinned hash is
  its `nodeModules.x86_64-linux`.

#### 3. Lock
- [x] 3 `nix flake update opencode`, run without the velocity override so nothing dirty reaches
  the lock.
  - verify: O1 — `git diff flake.lock` touches only the `opencode` node.
  — 2026-12-20: one hunk in the opencode node only: rev `bd15a6c2…`, ref `v2.6.6`,
  owner `anomalyco`, narHash `sha256-auOGbFQFl1APLnj6zF1GBdrsuwi7ee1/k46HgS/+O/4=`,
  lastModified 1797748585 (2026-12-20). No other node changed.

#### 4. Gate
- [x] 4 Stage the six files; `nix flake check` (override); toplevel build to
  `/tmp/opencode/opencode-2.6.6/result`; closure diff against `/run/current-system`.
  - verify: O2, O4.
  — 2026-12-20: six files staged; check → `all checks passed!`; build exit 0 (logs:
  `/tmp/opencode/opencode-2.6.6/{check,build}.log`); the evidence for the closure is under
  O2 and O4.

#### 5. Review
- [x] 5 The `reviewer` subagent on `git diff --cached` (O5); fix any finding, then re-run the
  check on the staged tree.
  — 2026-12-20: "No blocking issues found."; the one text fix is under O5, and the final
  `nix flake check` on the staged tree ended with `all checks passed!` (exit 0;
  `/tmp/opencode/opencode-2.6.6/check-final.log`).

## Tests / verification
Evaluation only, no sudo: the five-step check in `CLAUDE.md` (stage → `nix flake check` with the
velocity override → toplevel built to `/tmp/opencode/opencode-2.6.6/result` → closure diff →
reviewer). The binary is exercised from its store path (`--version`); the config-load and
CLI-surface comparisons ran before the plan on the identical derivation.

## Out of scope
- Taking upstream's `packages.<system>.opencode` output instead of calling the two files: it
  builds now that the hash reproduces, and would remove the per-bump `rev`/`hash` constants — but
  it changes the reviewed wiring and the version suffix (Nix's 7-char `shortRev` against the 8
  upstream uses). Its own plan if wanted.
- Any other flake input; `omni-update` is the user's.
- `configs/opencode/CONFIGURATION.md` line 59 names rust-anything `v5.3.1` where `flake.nix`
  has `v6.3.0` — drift that predates this plan; noticed, not touched.
- Historical text in `PLAN.md` and `docs/plan-archive.md`.

## Risks / open questions
- **The DB does not roll back with the system.** The first 2.6.6 start runs nine additive
  migrations on `~/.local/share/opencode/opencode.db`. `sudo nixos-rebuild switch --rollback`
  restores the 2.4.5 binary, not the DB, and 2.4.5 on a migrated DB is untested. Close every
  opencode session and copy `~/.local/share/opencode` (1.8 GB; `opencode*.db*` at the least)
  before the first start.
- **No Web UI.** The tag's Nix build is headless (`--skip-web-ui`): `opencode serve` works as
  an API, but its browser UI has nothing to serve. TUI, CLI and the MCP config are unaffected.
- **Tagged today.** v2.6.6 has had no soak. If it misbehaves, v2.6.5 is the same change with
  another tag — three constants (URL, `rev`, hash from that tag's `nix/hashes.json`).
- **Owner rename.** The lock will say `anomalyco`; the redirect makes both names equivalent
  today. `artcraft-upgrade.sh` is unaffected — opencode is not an artcraft row — and no comment
  repeats a `github:<owner>/<repo>/` prefix.
- A velocity-side failure in the gate is not from this plan.

## After the plan (user)
- [ ] Close running opencode sessions; back up the data:
  `cp -a ~/.local/share/opencode ~/.local/share/opencode.bak-2.4.5`.
- [ ] `omni-apply`.
- [ ] `opencode --version` prints `v2.6.6+bd15a6c2`; start a session.
- [ ] Commit this plan's files.
- [ ] Move this section to `docs/plan-archive.md` when done.

---

# PLAN — black GTK3 apps: `adw-gtk3-dark` + Velocity's GTK3 palette (`nixos-btw` + velocity)

Status: **in progress** (2026-12-20) — built, reviewed, committed (`7094083` + `8e7255f`, velocity `efa06b3`) and
applied (09:16, 09:30); the live GTK3 file is refreshed. Only the re-login (A8) and the visual check remain.
Date: 2026-12-20
Session scope: the user asked how to make every app black like Chromium (Thunar was the example), then said
"proceed with the safest way to do to this without breaking the existing functionality". This plan covers the
GTK3 family only: it is the one that is wrong today and cheap to fix. GTK4/libadwaita is already black, and Qt,
Electron and apps with their own theme engines are per toolkit / per app.

## Goal

Thunar — and every other GTK3 app — is painted from the live Velocity palette, black background today, the way
Chromium already is; nothing that GTK4/libadwaita, Qt or Chromium show now changes.

## Background (2026-12-20)

- Velocity already pushes the palette to all GTK apps: `ThemeService._syncGtk` writes
  `~/.config/gtk-4.0/gtk.css` (libadwaita dialect — `window_bg_color`, …) and `~/.config/gtk-3.0/gtk.css`
  (legacy dialect — `theme_bg_color`, …).
- Chromium is black because it looks those names up and paints itself. Thunar is grey because the session's
  GTK theme, `Adwaita-dark`, paints its widgets from literal colors in GTK's built-in stylesheet
  (`.background { background-color: #353535 }`) and references no named color, so user CSS cannot reach it
  (GTK 3.24.52 probe: user `@define-color theme_bg_color red` → still `#353535`).
- `adw-gtk3-dark` (nixpkgs `adw-gtk3` 6.5) is the only packaged GTK3 theme whose rules use named colors
  (`background-color: @window_bg_color`; 1188 usages of 36 names). GTK3 resolves a rule's `@name` against the
  user CSS (probe: no override `#222226`; libadwaita dialect in black → `#000000`). It reads the libadwaita
  dialect, which `gtk3ColorsCss` does not emit — today's GTK3 file covers 3 of those 1188 usages.
- `configs/hypr/environment.lua` exports `GTK_THEME=Adwaita:dark` session-wide; it overrides `gtk-theme-name`
  for every GTK app, so `gtk.theme.name` in `home/apps.nix` is inert until that line goes. The same variable
  makes libadwaita apps follow the GTK theme's sheet instead of their own (GTK 4.24.1 probe: a Hyprland-launched
  libadwaita app paints `#eeeeec`, a bar-launched one `#dadada`), so the safe move is to remove it, not to point
  it at the new theme.
- Who reads what (verified here): GTK3 host apps read `settings.ini` only; GTK 4 ignores `settings.ini` and
  reads the settings portal — the dconf value the `gsettings` line in `environment.lua` sets at every Hyprland
  start (aligned to `adw-gtk3-dark` in step 4). Apps launched from the bar, systemd or D-Bus already run without `GTK_THEME`.

## Acceptance criteria

- [x] A1 `gtk3ColorsCss` defines the 22 legacy names, the 27 libadwaita names and `sidebar_backdrop_color`
  (45 lines — 5 names are shared and written once); `gtk4ColorsCss` is byte-identical to before.
- [x] A2 Velocity's own gates pass: `settings/lib/theme-sync.test.mjs`, `tools/run-unit-tests`,
  `tools/check-all`.
- [x] A3 The GTK3 CSS the new generator produces from the live palette is identical to today's file in its
  legacy part, carries the 45 names, and a GTK3 probe on it under `adw-gtk3-dark` reports `bg=#000000`.
- [x] A4 `~/.config/gtk-3.0/settings.ini` names `adw-gtk3-dark` and the theme is installed under
  `/etc/profiles/per-user/nikos/share/themes/`.
  — 2026-12-20: built and, after `omni-apply`, deployed: `gtk-theme-name=adw-gtk3-dark`; the themes
  directory lists `adw-gtk3`, `adw-gtk3-dark`.
- [x] A5 `environment.lua` no longer exports `GTK_THEME`; its `GTK_APPLICATION_PREFER_DARK_THEME` and Qt
  lines are unchanged; its `gsettings … gtk-theme` line names `adw-gtk3-dark`.
  — 2026-12-20: deployed file: `GTK_THEME` export 0, `GTK_APPLICATION_PREFER_DARK_THEME` 1, Qt lines 3
  (untouched in the diff), `Adwaita-dark` 0, `gsettings … gtk-theme adw-gtk3-dark`.
- [x] A9 No GTK-theme writer names `Adwaita-dark` any more (Qt's `adwaita-dark` style is a different
  setting): the built `hm-dconf.ini` (derived by HM from `gtk.theme.name`) and `environment.lua` agree on
  `adw-gtk3-dark`, so dconf gets the same value from a switch and from a Hyprland start.
  — 2026-12-20: built `hm-dconf.ini` `gtk-theme='adw-gtk3-dark'` = `environment.lua`; the live value after
  `omni-apply` is `'adw-gtk3-dark'`.
- [x] A10 The Theme engine and the global dark-mode plumbing are untouched by this change, and every palette
  the engine applies still lands 1:1: its GTK4 output is byte-identical to before for every palette; its GTK3
  output keeps all 22 legacy lines and adds 23; with OLED Pure Black on, the GTK3 background is `#000000` for
  every preset and every custom theme (added on request after `omni-apply`).
  — 2026-12-20: `gtk3ColorsCss` has one caller (`_syncGtk`, ThemeService.qml:1392), reached from every apply
  path through the one `_syncers` registry; nothing in velocity writes a theme name; the Stylix seed is
  byte-identical across the last three HM generations. `/tmp/opencode/gtk3-black/engine-proof.mjs` ran the
  engine's own `normalizeBundle` → `clampOLED` over 7 presets, 9 custom themes, the live palette and 4
  synthetic sources, both clamp states (41 palettes), through the HEAD and the staged generator: 2870 checks,
  0 FAIL (GTK4 identical; the 22 legacy lines identical; 45 unique names; 16 valid tokens each). GTK3 probe:
  34/34 emitted files painted exactly their `window_bg_color`, 27 pure black (= the clamp-on set);
  `GTK_APPLICATION_PREFER_DARK_THEME=1` and dconf `color-scheme 'prefer-dark'` unchanged.
- [x] A6 `nix flake check` passes and the toplevel builds — evaluation only, no sudo.
  — 2026-12-20: `all checks passed!`; toplevel `/nix/store/6sfm8z3sxb…-nixos-system-nixos-btw-26.11.20261217.d33083e`.
- [x] A7 The closure diff adds `adw-gtk3-6.5`, drops `gnome-themes-extra-3.28`, and nothing else.
  — 2026-12-20: +15 = `adw-gtk3-6.5` + 14 rebuilt HM/system paths; −15 = their old versions +
  `gnome-themes-extra-3.28`; `hm-putter.json` and the fontconfig file identical modulo store paths.
- [ ] A8 (after `omni-apply` + re-login, user) Thunar opens with a black background.

## Files to touch

| File | Change |
|---|---|
| `PLAN.md` | this section |
| `~/.config/quickshell/settings/lib/theme-sync.mjs` | `gtk3ColorsCss` also emits the libadwaita dialect + `sidebar_backdrop_color`; both comments rewritten |
| `~/.config/quickshell/settings/lib/theme-sync.test.mjs` | GTK3 count 22 → 45, new asserts, "no leak" assert now one-way |
| `home/apps.nix` | GTK theme `Adwaita-dark` / `gnome-themes-extra` → `adw-gtk3-dark` / `adw-gtk3`, with the why |
| `configs/hypr/environment.lua` | drop the `GTK_THEME` export (comment: the theme comes from HM's `settings.ini`); point the `gsettings … gtk-theme` line at `adw-gtk3-dark` so it matches what HM writes to dconf |

`ThemeService.qml` needs no change: it already writes whatever `gtk3ColorsCss` returns.

## Conventions

- Nix: 2-space indent, `# ── n. Title ──` section banners, the why next to the value.
- Lua: `hl.env(name, value)`, dashed comment banners.
- Velocity `.mjs`: 4-space indent, header + concatenated `"@define-color name " + value + ";\n"` lines, last
  line without a trailing `+`. Tests use `ok(condition, "label")`.
- Quickshell hot-reloads on save, so the `.mjs` pair is edited and tested on a scratch copy and copied over
  only when green.

## Steps

#### 1. Velocity: `gtk3ColorsCss` emits both dialects
- [x] On a scratch copy of the two files, append to `gtk3ColorsCss` the 22 libadwaita names missing from the
  legacy list (same mappings as `gtk4ColorsCss`; `borders`, `insensitive_fg_color`, `warning_color`,
  `error_color`, `success_color` are shared and not repeated) plus `sidebar_backdrop_color = background`;
  rewrite both comments; in the test set the GTK3 count to 45, assert `window_bg_color #000000`,
  `card_bg_color #161616`, `sidebar_backdrop_color #000000` and keep "gtk4 has no `theme_*`" as a one-way
  check. Copy the green files over, run the three gates in place, stage them in velocity.
- verify: `node settings/lib/theme-sync.test.mjs` (in place) prints the new assert count with no failure;
  `tools/run-unit-tests` and `tools/check-all` end in OK; `git -C ~/.config/quickshell diff --cached --stat`
  lists exactly the two files.
  — 2026-12-20: scratch and in place `theme-sync.test: 93 asserts`, 0 FAIL (was 88); `run-unit-tests:
  OK (45 suites)`; `tools/check-all` exit 0 (`check-ssot: OK`, `check-tools: OK`); staged in velocity:
  `settings/lib/theme-sync.mjs` (+31/−5), `settings/lib/theme-sync.test.mjs` (+12/−4).

#### 2. The GTK3 CSS is proven on the live palette
- [x] Run the real generator offline on the live palette. The running bar keeps the module it started
  with — Quickshell reloaded nothing when the `.mjs` changed, and an IPC re-apply rewrote the file with
  the OLD generator — so the live shell is left alone and the live file is refreshed after its next start.
- verify: regenerated GTK4 CSS is byte-identical to the live `gtk-4.0/gtk.css`; the legacy part of the
  regenerated GTK3 CSS is byte-identical to the live `gtk-3.0/gtk.css`; GTK3 probe (`probe.py`,
  `GTK_THEME=adw-gtk3-dark`) → today's file `bg=#222226`, new file `bg=#000000`.
  — 2026-12-20: all three hold (`node /tmp/opencode/gtk3-black/gen.mjs`; live palette background
  `#000000`, text `#dadada`, accent `#d71921`; 45 defines of which 22 already live).

#### 3. `home/apps.nix`: the GTK theme becomes `adw-gtk3-dark`
- [x] `gtk.theme.name = lib.mkForce "adw-gtk3-dark"`, `package = pkgs.adw-gtk3`, plus a comment naming the
  reason (literal vs named colors) and the `environment.lua` pairing.
- verify: after step 5, `~/.config/gtk-3.0/settings.ini` in the built generation names `adw-gtk3-dark`.
  — 2026-12-20: the built `settings.ini` names it, and so does the deployed one after `omni-apply`. The
  comment also says why `lib.mkForce` (reviewer finding).

#### 4. `configs/hypr/environment.lua`: drop the session-wide `GTK_THEME`
- [x] Delete `hl.env("GTK_THEME", "Adwaita:dark")` and leave a comment: the theme comes from HM's
  `settings.ini` (`home/apps.nix`), and a `GTK_THEME` value would win over it and pull libadwaita apps onto
  the GTK theme's sheet. Also point the `gsettings … gtk-theme` line at `adw-gtk3-dark`: HM's dconf module
  derives that key from `gtk.theme.name` (seen in the built `hm-dconf.ini`), so leaving `Adwaita-dark` there
  would leave two writers disagreeing — plain GTK4 apps (the portal file chooser) read the dconf value through
  the settings portal. Decided with the user on 2026-12-20.
- verify: `grep -c 'hl.env("GTK_THEME"' configs/hypr/environment.lua` → `0` (the explanatory comment may
  name the variable); `grep -c GTK_APPLICATION_PREFER_DARK_THEME
  configs/hypr/environment.lua` → `1`; `grep -c Adwaita-dark configs/hypr/environment.lua` → `0`; the Qt
  lines are untouched in the diff; the built `hm-dconf.ini` says `gtk-theme='adw-gtk3-dark'`.
  — 2026-12-20: `0` / `1` / `0`; the built `hm_environment.lua` differs from the old one in exactly three
  hunks (the export replaced by its comment, the `gsettings` comment, the theme name); built `hm-dconf.ini`
  `gtk-theme='adw-gtk3-dark'`.

#### 5. Stage and evaluate
- [x] `git add` the three flake files, then `nix flake check` with the velocity override.
- verify: ends with `all checks passed!`.
  — 2026-12-20: staged 3 files (+204/−8); `all checks passed!`, re-run after the step-4 alignment and
  after the step-7 fixes.

#### 6. Build the toplevel and diff the closure
- [x] Build to `/tmp/opencode/gtk3-black/result` with the same override; `nix path-info -r` against
  `/run/current-system`.
- verify: added = `adw-gtk3-6.5` and nothing else unexpected; removed = `gnome-themes-extra-3.28` only.
  — 2026-12-20: `/nix/store/6sfm8z3sxb…-nixos-system-nixos-btw-26.11.20261217.d33083e`; added 15
  (`adw-gtk3-6.5` + 14 rebuilt HM/system paths), removed 15 (their old versions +
  `gnome-themes-extra-3.28`). `/run/current-system` is this path after `omni-apply`.

#### 7. Review
- [x] `reviewer` subagent on both staged diffs (`~/.omni-nix`, `~/.config/quickshell`).
- verify: no blocking finding; anything raised is fixed and the gates re-run.
  — 2026-12-20: no blocker. Should-fix (the GTK3 output had spot-checks only) fixed with a full-literal `eq`,
  mutation-tested (two wrong values now fail where the spot checks passed them); nits fixed (`lib.mkForce`
  reason in `home/apps.nix`, A1/A9 wording). Gates re-run: `theme-sync.test: 94 asserts`, `run-unit-tests`
  OK, `check-all` OK, `nix flake check` passed; toplevel identical to the applied one. Follow-up review on
  the fixes: confirmed, no remaining problems.

## Tests / verification

Evaluation only, no sudo: the five-step check in `CLAUDE.md` (stage → `nix flake check --override-input velocity
"git+file:///home/nikos/.config/quickshell?dirty=1"` → toplevel built to `/tmp/opencode/gtk3-black/result` →
closure diff → reviewer), plus Velocity's own node gates, the GTK3 probe on the real generated file, and the
Theme-engine proof (`/tmp/opencode/gtk3-black/engine-proof.mjs`, scratch) for A10.

## Out of scope

- Qt (`QT_STYLE_OVERRIDE=adwaita-dark`, `QT_QPA_PLATFORMTHEME=qt5ct` — not installed), Electron apps, and apps
  with their own theme engines (Blender, DaVinci Resolve, OBS): per toolkit / per app.
- The GTK4/libadwaita output (`gtk4ColorsCss`): libadwaita apps are black today.
- Stylix / matugen, `CLAUDE.md`, velocity's own `PLAN.md`.

## Risks / open questions

- **The look changes, not only the color.** GTK3 apps go from Adwaita to adw-gtk3 (flat, rounded,
  libadwaita-style widgets). Rollback is one switch.
- **Ninety of 1188 usages keep theme defaults** (shade colors, `panel_fg_color`, palette names like `red_4`);
  the one visible case — an unfocused sidebar — is covered by `sidebar_backdrop_color`.
- **`gnome-themes-extra` leaves the closure** (18.5 MB; its only referrer was `home-manager-path`). Harmless:
  it ships no `gtk-4.0` dir, so GTK4 never loaded it; GTK3 host apps now use `adw-gtk3-dark`; no GTK2 app is
  in the system closure.
- **Plain GTK4 apps change their stylesheet** (the portal file chooser is the visible one): dconf
  `gtk-theme='adw-gtk3-dark'` makes them load adw-gtk3's `gtk-4.0` port instead of GTK's built-in fallback
  sheet, so Velocity's `gtk-4.0` palette reaches them (black). Verified by probe only, not by eye: GtkSettings
  takes the name from the session dconf (a throwaway db is ignored), and plain GTK4 loads the port and
  honours the named-color overrides (`#dadada` on black). Reverting is one line in `environment.lua` plus the
  dconf key, which HM then derives again from `home/apps.nix`. libadwaita apps ignore the name.
- **Takes effect after re-login.** The exported `GTK_THEME` only disappears with a new Hyprland session; until
  then Hyprland-launched GTK apps keep today's look.
- **The live bar runs the old generator until it restarts.** `quickshell-bar.service` does not reload `.mjs`
  changes; `gtk-3.0/gtk.css` gets its 23 new lines at the first theme action after that.
- **Without Velocity's file** (deleted by hand) `adw-gtk3-dark` alone is `#222226`, not pure black.
- A velocity-side failure in the gate is not from this plan.

## After the plan (user)
- [x] `omni-apply`.
  — 2026-12-20 09:16: `/run/current-system` is the reviewed build; Home Manager activation finished
  (`dconfSettings`, `linkGeneration`), no `.backup` files, live dconf `gtk-theme` is `'adw-gtk3-dark'`.
  — 2026-12-20 09:30: second apply, after the commits — `/run/current-system` is the same path `6sfm8z3sxb…`
  (they changed no derivation); dconf `gtk-theme` `'adw-gtk3-dark'`, `color-scheme` `'prefer-dark'`.
- [ ] Log out and back in.
- [x] Refresh the live GTK3 file once — the service writes only on a theme action, and the bar must have
  started once since the `.mjs` change: `qs -c bar ipc call theme applyCustomTheme vector` (or pick the
  theme in the dashboard), then `grep -c '^@define-color' ~/.config/gtk-3.0/gtk.css` → `45`.
  — 2026-12-20: bar restarted 09:30:52 (`quickshell-bar.service`, pid 145017), theme action 09:31:37.
  `~/.config/gtk-3.0/gtk.css` has 45 defines and is byte-identical to the file predicted from the new
  generator; `gtk-4.0/gtk.css` is byte-identical to the copy taken before the change. GTK3 probe on the live
  file: `#000000`, no CSS parse errors. Bar journal since the restart: only the Bluetooth page-timeout lines
  that the 05:00 start also printed (23), nothing from theming.
- [ ] Verify: `grep gtk-theme-name ~/.config/gtk-3.0/settings.ini` → `adw-gtk3-dark`;
  `systemctl --user show-environment | grep -c '^GTK_THEME='` → `0`;
  `dconf read /org/gnome/desktop/interface/gtk-theme` → `'adw-gtk3-dark'` (also after a Hyprland restart);
  Thunar opens black with a red accent, and so does any plain-GTK4 dialog (portal file chooser); Ghostty,
  zenity and Chromium look as before.
  — 2026-12-20 09:34: the three commands hold (`adw-gtk3-dark`, `0`, `'adw-gtk3-dark'`). The visual part
  waits for the re-login: until then a GTK3 app launched by a Hyprland keybind still inherits
  `GTK_THEME=Adwaita:dark` and paints `#353535` (as before the change); one launched from the bar paints
  `#000000`.
- [ ] Rollback if wanted: `sudo nixos-rebuild switch --rollback` (theme, `settings.ini`, `environment.lua`);
  Velocity's extra names are inert under `Adwaita-dark`.
- [x] Commit this plan's files (both repos).
  — 2026-12-20: `omni-nix` was committed as `7094083` before the review; the step-7 fixes to
  `home/apps.nix` (comment) and this ledger are newer than that commit. Velocity: two files staged, not
  committed.
  — 2026-12-20 09:30: both committed — `omni-nix` `8e7255f Black Mode` (on `7094083`), velocity `efa06b3
  Theme Sync`; both trees clean. (Ledger lines timed 09:30 and later are newer than both.)
- [ ] Move this section to `docs/plan-archive.md` when done.

---

# PLAN — `llm-gateway` as a supervised user unit, started at login (`nixos-btw`)

Status: **planned, not built** (2026-12-23) — written in the build session on the owner's "we
also need to autostart it when the computer starts". Decided with the owner: at login, not at
boot (nothing uses the gateway before a login and its keys are the user's), and the cargo
release binary (the flake declares the unit; it does not build the gateway). To be executed in a
fresh build session. `omni-apply` and the commit are the user's.

**Amended 2026-12-26.** This section is replaced by stage 3 of
`/home/nikos/.opencode/plan/llm-gateway/PLAN-roadmap.md` (approved by the owner): the unit starts
at boot (`users.users.nikos.linger = true`), and the wrapper names no provider and no key file —
keys live in the gateway's vault and the only secret file it reads is the admin token. Build
that stage, not this section; move this section to `docs/plan-archive.md` once it is applied.

## Goal

After a login the gateway is up on `127.0.0.1:8090` — supervised, restarted when it dies, started
and stopped with `systemctl --user` — so the `gateway*` models work with no hand-started
terminal.

## Inputs / outputs and an example

- In: `~/github/ngeran/llm-gateway/target/release/llm-gateway` and its live `config.toml` (both
  outside this flake); three files under `~/.config/secrets/`.
- Out: `home/llm-gateway.nix` — one user unit and one store-path start script that holds paths
  only.
- Example: `systemctl --user status llm-gateway` → `active (running)` right after a login;
  `systemctl --user kill -s KILL llm-gateway` → `active` again within 10 s.

## Acceptance criteria

- [ ] A1 `home/llm-gateway.nix`, imported in `home/default.nix`, declares
  `systemd.user.services.llm-gateway` with `WorkingDirectory` = the gateway repo (its
  `vault_path` and `routes_path` are relative), `Restart = "on-failure"`, `RestartSec = 3`,
  `TimeoutStopSec = 20` (the gateway drains in-flight answers and never forces a quit itself)
  and `Install.WantedBy = [ "default.target" ]` — the repo's existing pattern (the polkit agent
  in `home/quickshell.nix`, `wallpaper-engine`).
- [ ] A2 `ExecStart` is a Nix-store script (`pkgs.writeShellApplication`, the pattern of
  `home/hypridle.nix`'s gate) that reads `zai_key` → `ZAI_API_KEY`, `nvidia_key` →
  `NVIDIA_NIM_API_KEY` and `llm_gateway_admin_token` → `GATEWAY_ADMIN_TOKEN` — each guarded by
  its file, stripped like the `programs.bash.initExtra` exports — and `exec`s the release binary
  with `config.toml`. It holds paths only: no key-shaped string in the store file, no secret on
  a command line.
- [ ] A3 Missing binary or config (a `cargo clean`, a moved repo) → one clear journal line and a
  clean exit, no restart loop; a crashed gateway → restarted after 3 s.
- [ ] A4 Builder-side proof with the built script and nothing else on 8090: `/healthz` is 200; a
  prompt on `gateway/smart` is answered (the scratch harness of 2026-12-23); stopped after; no
  listener or process left.
- [ ] A5 `nix flake check` → `all checks passed!`; the toplevel builds; the closure diff is the
  new script + Home-Manager plumbing + the changed docs, nothing else.
- [ ] A6 `configs/opencode/CONFIGURATION.md`: the start command is the unit's (`systemctl --user
  start|status|restart llm-gateway`, `journalctl --user -u llm-gateway`); §2 says the admin token
  is read by the unit; the troubleshooting row "every call connection refused" points at the
  unit. `CLAUDE.md`'s file map and gateway bullet match. `PLAN.md`'s carried item "Start the
  gateway…" is closed or reworded.
- [ ] A7 (after `omni-apply`, user) `systemctl --user is-enabled llm-gateway` → `enabled`,
  `is-active` → `active`; `systemctl --user cat llm-gateway` shows paths only; the kill/restart
  example holds; after a re-login the unit is up with no terminal; in a new shell
  `opencode models | grep '^gateway/'` lists the seven rows and a prompt on `gateway/smart` is
  answered; `journalctl --user -u llm-gateway -n 20` (masked) ends with `gateway listening on
  127.0.0.1:8090`.

## Files to touch

- `home/llm-gateway.nix` (new) — the unit and the start script.
- `home/default.nix` — one import.
- `configs/opencode/CONFIGURATION.md` — §2 token row, §4 start line, two troubleshooting rows.
- `CLAUDE.md` — the `home/` siblings list, the file-map row, the gateway bullet.
- `PLAN.md` — the carried item; this ledger.

## Conventions

- Follows `home/hypridle.nix` (a supervised daemon with a `writeShellApplication` in front) and
  `home/quickshell.nix` (`default.target`).
- Secrets: paths in the store, values only in the process environment (`CLAUDE.md`, "Secrets
  pattern").
- Gate after each step, by path: `git add` → `nix flake check` (velocity override) → toplevel
  build → closure diff → reviewer. `home/artcraft/versions.json`, `flake.nix` and `flake.lock`
  are staged by someone else: never stage them, never commit them.

## Steps

#### 1. Unit + start script
- [ ] Write `home/llm-gateway.nix`, import it in `home/default.nix`.
- verify: gate (stage the two files by path → `all checks passed!` → toplevel builds); the unit
  file from the built tree passes `systemd-analyze --user verify`; `ExecStart` is a store path;
  the script has 0 matches for `(gw-|sk-|nvapi-)[A-Za-z0-9_-]{12,}|[0-9a-f]{32}`.

#### 2. Run the built script directly
- [ ] With nothing else on 8090: start the store-path script, probe, stop it.
- verify: A4.

#### 3. Docs
- [ ] `CONFIGURATION.md`, `CLAUDE.md`, the carried item.
- verify: A6; the gate again (A5).

#### 4. Review
- [ ] Reviewer on `git diff --cached`; fix, re-run the gate.
- verify: no blocking finding.

## Out of scope

- Building the gateway in Nix (a flake input + a Rust build), lingering / start at boot, a
  system service, the vault (off by design: no master key), gateway code.

## Risks

- Two gateways never share 8090: while the unit runs, the old hand command exits with "port in
  use" — the docs say so.
- A `cargo clean` or a half-finished rebuild leaves the unit without a binary: A3's clear line,
  then `cargo build --release --locked` and `systemctl --user start llm-gateway`.
- A stop waits at most 20 s for answers still streaming, then kills: an answer longer than that
  is cut at stop time. Shorter stops are not worth a hung unit.

## After the plan (user)

- [ ] `omni-apply`.
- [ ] A7's checks, in a new shell.
- [ ] Commit this plan's files (by path).
- [ ] Move this section to `docs/plan-archive.md` when done.

---

# PLAN — Strata behind llm-gateway: a pass per app, OpenCode fixed, XAOS on the LAN

Status: **built, verified and reviewed — awaiting the user's commit and `omni-apply`** (2026-12-26). Follows the `programs.strata`
plan of the same day: Strata was exposed on `0.0.0.0:8080` with one shared key (`dc73c98`). XAOS is an
app on another device of the LAN. The user chose to put everything local behind llm-gateway, where
each app gets its own visitor pass.

## Goal

- OpenCode reaches the local model again. Its direct `strata` provider sends the placeholder
  `strata-local` while Strata enforces a key — every request is a `401`.
- XAOS gets its own key: a gateway visitor pass named `xaos`, limited to the local nicknames.
- Strata returns to `127.0.0.1`; the gateway is the only door to it. Port 8080 closes, the gateway's
  24681 opens on the LAN, and its dashboard and `/admin/*` stay on loopback.
- Keys with an expiry date: **not possible today.** Neither Strata `0.1.78` nor llm-gateway has one
  (verified in both sources: no expiry, no issue or revoke command). It belongs in the gateway repo
  as its own feature.

## Inputs / outputs and an example

- In: `~/.config/secrets/strata_api_key` (made by the previous plan); the gateway's `config.toml`
  and vault; `llm-gateway new-key` and `vault-add` (the verb comes first — otherwise the binary
  starts a server).
- Out: a `[[keys]]` entry named `xaos` in the gateway's config; `~/.config/secrets/llm_gateway_key_xaos`
  (the pass, mode 0600); Strata's key in the gateway vault for `strata` and `strata_anthropic`; the
  gateway on `0.0.0.0:24681` with `admin_listen = "127.0.0.1:8081"`; the flake opens 24681 and sets
  `programs.strata` back to its default.
- Example, from the XAOS device (`10.0.0.31` is this machine's DHCP address today):

  ```
  $ curl -s -o /dev/null -w '%{http_code}\n' http://10.0.0.31:24681/v1/models
  401
  $ curl -s -o /dev/null -w '%{http_code}\n' -H "Authorization: Bearer $XAOS_PASS" http://10.0.0.31:24681/v1/models
  200
  $ curl -s -o /dev/null -w '%{http_code}\n' -H "Authorization: Bearer $XAOS_PASS" -H 'Content-Type: application/json' \
      -d '{"model":"glm-5.4","messages":[{"role":"user","content":"hi"}]}' http://10.0.0.31:24681/v1/chat/completions
  403    # {"error":{"message":"this key may not use that model","type":"gateway_error"}}
  ```

## Acceptance criteria

- [x] A1 OpenCode answers on `strata/qwen4-35b-a3b-ud-q4_k_xl` and on `gateway/local-qwen#fast`
  (a real `opencode run`).
- [x] A2 The gateway listens on `0.0.0.0:24681` and `127.0.0.1:8081` only; `/dashboard` is `404` on
  24681 and served on 8081.
- [x] A3 No pass → `401`; the `xaos` pass → `200` on the local nicknames, `403` (`this key may not
  use that model`) on a model outside its list;
  the `opencode` pass keeps working.
- [x] A4 `vault-list` shows a key for `strata` and for `strata_anthropic`; `local-qwen` through the
  gateway answers while Strata still enforces its key.
- [x] A5 The `xaos` pass exists only in `~/.config/secrets/llm_gateway_key_xaos` (0600) — never in a
  tracked file, a log or the chat.
- [x] A6 The gate passes; `networking.firewall.allowedTCPPorts` is `[ 22 24681 ]`; `programs.strata`
  is back to `host "127.0.0.1"`, `exposed false`; no key-shaped string is staged.
- [x] A7 The docs give the new addresses and the dashboard URL `http://127.0.0.1:8081/dashboard`.

## Files to touch

| File | Change |
|---|---|
| `PLAN.md` | This section; open items 46 / 50 / 58 as the facts change |
| `hosts/desktop/default.nix` | A section that opens 24681/tcp |
| `home/default.nix` | `programs.strata` back to `enable = true` only (the `host` line goes) |
| `modules/apps/opencode.nix` | `gateway.local-qwen` gets image input, reasoning, `fast`/`deep` variants |
| `configs/opencode/CONFIGURATION.md` | Line 41 (`apiKey`), 82–85 (the LAN door, the dashboard), 96–99 (Strata on loopback) |
| `CLAUDE.md` | The `strata.nix` bullet and the file-map row: loopback again, the gateway is the LAN door |

Outside the flake, untracked, by hand: `~/.config/opencode/opencode.jsonc`, the gateway's
`config.toml` and `vault.json`, `~/.config/secrets/llm_gateway_key_xaos`, and one backup each for
the two config files under `~/.config/secrets/`.

## Conventions

- The gate after every flake step, as in the previous plan: `git add` → `nix flake check` →
  `nix build` → closure diff → reviewer.
- Banner-comment sections in `hosts/desktop/default.nix`; the firewall option is
  `networking.firewall.allowedTCPPorts` (as `modules/ssh.nix` and the Strata section use it).
- Model definition syntax: the `variants` block of `modules/apps/opencode.nix` (lines 610–630) and
  the existing `local-qwen` entry.
- Secrets stay under `~/.config/secrets/` (0600), never on a command line, never in the chat.
  Backups of unmanaged files go there too (`llm-gateway-config.toml.bak-20261226-0954` is the
  user's own precedent).
- `configs/opencode/CONFIGURATION.md` is edited under `configs/` (it is deployed per file);
  `CLAUDE.md` keeps the file map and the Secrets-pattern paragraph true.

## Steps

- [x] S0 — OpenCode's direct provider (unmanaged file, by hand). Backup
  `~/.config/opencode/opencode.jsonc` to `~/.config/secrets/opencode.jsonc.bak-20261226` (0600);
  line 9 `"apiKey": "strata-local"` → `"apiKey": "{env:LOCAL_STRATA_API_KEY}"`. The flake exports
  the variable from `strata_api_key`; on loopback Strata accepts any key, so the same line stays
  right once Strata is back on `127.0.0.1`.
  - verify: `LOCAL_STRATA_API_KEY="$(tr -d '\n\r ' < ~/.config/secrets/strata_api_key)" opencode run --standalone -m strata/qwen4-35b-a3b-ud-q4_k_xl "Reply with exactly: OK"`
    answers (today: `401`).
- [x] S1 — Strata's key into the gateway vault (cwd `~/github/ngeran/llm-gateway`;
  `GATEWAY_MASTER_KEY_FILE=/home/nikos/.config/secrets/llm-gateway-master.key`):
  `vault-list`; `tr -d '\n\r ' < ~/.config/secrets/strata_api_key | llm-gateway vault-add strata config.toml`;
  the same for `strata_anthropic`; `vault-list` again.
  - verify: with the `opencode` pass, a chat completion on `local-qwen` answers `200` (today `401`
    from Strata); `vault-list` shows both providers.
- [x] S2 — The gateway on the LAN (`config.toml`, untracked). Backup to
  `~/.config/secrets/llm-gateway-config.toml.bak-20261226` (0600). `listen = "0.0.0.0:24681"`,
  `admin_listen = "127.0.0.1:8081"`, the stale "no key needed" comment fixed, and a new
  `[[keys]]` entry: `name = "xaos"`, the hash from `llm-gateway new-key` (captured, never echoed),
  `models = ["local-qwen", "claude-local-gw"]`, `requests_per_minute = 60`. The pass goes to
  `~/.config/secrets/llm_gateway_key_xaos` (0600). Then `systemctl --user restart llm-gateway`.
  - verify (A2, A3, A5): `systemctl --user is-active llm-gateway`; `ss -ltn` shows `0.0.0.0:24681`
    and `127.0.0.1:8081` only; no pass → `401`; the `xaos` pass → `200` on `/v1/models` and on a
    one-token chat on `local-qwen`, `403` on `glm-5.4`; the `opencode` pass unchanged;
    `http://10.0.0.31:24681/dashboard` → `404`, `http://127.0.0.1:8081/dashboard` → served;
    `stat -c '%a' ~/.config/secrets/llm_gateway_key_xaos` → `600`.
- [x] S3 — The flake's door moves. `hosts/desktop/default.nix`: a banner section opens 24681/tcp
  (the gateway's own listen address is its `config.toml`'s business; its dashboard stays on
  loopback). `home/default.nix`: the `host` line and its comment go.
  - verify: the gate; `nix eval` of `networking.firewall.allowedTCPPorts` → `[ 22 24681 ]` and of
    `programs.strata` → host `"127.0.0.1"`, `exposed false`; the activation in the built
    Home Manager generation calls `--access local`; the preset on disk is untouched until the
    user's switch.
- [x] S4 — `gateway/local-qwen` gets what the direct provider had (`modules/apps/opencode.nix`):
  `capabilities.input = [ "text" "image" ]`, `capabilities.reasoning.supported = true`, and the
  variants `fast` / `deep` (`body.chat_template_kwargs.enable_thinking` false / true).
  - verify: the gate; `opencode run --standalone -m 'gateway/local-qwen#fast' "Reply with exactly: OK"`
    answers.
- [x] S5 — Docs: `configs/opencode/CONFIGURATION.md` and `CLAUDE.md` as listed above; `PLAN.md`
  open item 50 (the dashboard URL).
  - verify: the gate; `grep -n '24681\|8081' configs/opencode/CONFIGURATION.md CLAUDE.md PLAN.md`
    shows the new addresses and nothing puts the dashboard on 24681.
- [x] S6 — The reviewer on the whole staged diff, then the report.

## Out of scope

- Key expiry: a gateway feature, its own task in that repo.
- HTTPS on the LAN door. The gateway's README recommends it before going beyond localhost; the home
  LAN stays plain HTTP for v1.
- The `local-only` template keeps the direct `strata` provider on purpose: its policy is
  provider-level, and allowing `gateway` would let cloud nicknames into local-only projects.
- The default model, the other gateway nicknames, llm-gateway's source code.

## Risks

- Plain HTTP on the LAN: the pass authenticates, it does not encrypt.
- The gateway vault now holds Strata's key (encrypted with the master key; `vault.json` is 0600).
- Between `omni-apply` and the Strata relaunch the server still enforces its key. Harmless: the
  gateway has it in the vault and the direct provider gets it from the exported variable.
- `10.0.0.31` is a DHCP address; if it changes, XAOS needs the new one.
- The gateway refuses to start on a bad config (a taken port, a misspelled option): the restart
  fails loudly and the backup restores in one copy.

## After the plan (user)

- [ ] `omni-apply` (closes 8080, opens 24681, the preset goes back to `local` without a key).
- [ ] `strata launch --stop --preset qwen4 && strata launch --preset qwen4` — the running server
  keeps its old address until then.
- [ ] A new terminal; A1's checks.
- [ ] Copy the pass from `~/.config/secrets/llm_gateway_key_xaos` to XAOS: base URL
  `http://10.0.0.31:24681/v1` (OpenAI format), or `http://10.0.0.31:24681` with the nickname
  `claude-local-gw` for a client that speaks Anthropic's `/v1/messages`.
- [ ] A3 from the XAOS device itself.
- [ ] Commit this plan's files (by path).
- [ ] Move this section to `docs/plan-archive.md` when done.

---

# PLAN — Unsloth Studio on NixOS, and the fine-tuning inventory (`nixos-btw`)

Status: **built and applied; fixed twice after installer runs — awaiting the third `omni-apply`,
the installer re-run and the commit** (2026-12-28). Steps 1–3 done in the build session the same
day (gates 2–5 passed; review: no blockers, four nits applied). The user's first installer run
ended "limited: Unsloth optimized llama.cpp unavailable", exit 1 — the venv's Python had no CA
bundle (step 4); the second, after that fix, ended the same way on the prebuilt engines' missing
libraries (step 5: the `LD_LIBRARY_PATH` both wrappers now set). Nothing on disk is removed.

Date: 2026-12-28
Session scope: the inventory (Background) → steps 1–3. The installer run is the user's.

## Goal

- A beginner fine-tuner has, on this machine, everything to go from zero to hero: a UI to train
  without code (Unsloth Studio), a code path for when the UI is not enough (`#llm`), a way to serve
  and test the result (Ollama), and the GPU, token and disk space behind them.
- Unsloth Studio gets its own Nix file, `home/unsloth.nix`, with what it needs on NixOS: the
  launcher, the installer helper, the app-menu entry — in the Strata split: the flake owns the
  entry points, the official installer owns the payload (Python, uv, torch, Unsloth).
- The inventory says what is kept, what is added and what is not needed. Nothing is removed today.

## Background (2026-12-28) — the inventory

### The four pieces a fine-tuner needs

| Piece | What is here | Verdict |
|---|---|---|
| GPU + driver | RTX 5080, 16 GB VRAM; driver 620.73.04 (Studio asks ≥ 570 for an RTX 50); `modules/nvidiagpu-compute.nix` | keep |
| Train — the UI | nothing: no `unsloth` anywhere, no flatpak | **add — Unsloth Studio** (browser UI; `unsloth studio -p 8888`, loopback, a password on the first visit) |
| Train — code | `templates/llm` (`#llm` devShell: uv, Python 3.12, torch 2.14.1+cu130, unsloth 2026.11.8, Triton; `just gpu-check`) | keep — the "hero" level |
| Serve / test | `modules/ollama.nix` (`ollama-cuda`, on demand: `sudo systemctl start ollama`); the model `qwen2.5-1.5b-ngeran` | keep |

### What is on the machine — keep

- In the flake: `modules/nvidiagpu-compute.nix`; `templates/llm`; `modules/ollama.nix`;
  `modules/apps/dev-tools.nix` (`uv`, `git`, `git-lfs`, `just`); `modules/apps/programming.nix`,
  which exports `HF_TOKEN` from `~/.config/secrets/hf_token` (exists, 0600) in interactive shells.
- Tools: `uv 0.13.10`, `git 2.56.1`, `just`; nix-ld is on (foreign binaries such as astral's uv
  run); uv-managed CPython 3.12.13 and 3.14.6, with `libpython` and the headers (Triton's kernel
  launcher compiles against them).
- Disk: `/` 1.5 T free; `/mnt/INLAND-500GB` 214 G free; `/mnt/WD_BLACK-500GB` 422 G free;
  `~/.cache/uv` 21 G (the shared wheel cache).
- Work: `/mnt/INLAND-500GB/tune-models/qwen2.5_1.5b` — the first real fine-tune (2026-12-12, from
  `#llm`; `just train → just export → just ollama-import`; git initialised, **no commit yet**);
  `/mnt/INLAND-500GB/llm/` — the 2026-11-28 llm-check workspace: 35 G of real weights (Qwen3-8B and
  Qwen3-0.6B in bnb-4bit, gemma-4-E4B, granite-4.2-8b) plus `docs/AI-WORKFLOW_v1.md`;
  `/mnt/INLAND-500GB/Strata-Models/` 70 G (inference).
- Missing globally, and fine: `cmake`, `cc`, `make`, `pkg-config` — the rule of `dev-tools.nix` is
  that toolchains live in project shells. For Studio the launcher scopes a C compiler in (Triton
  JIT); the installer must not see one (below).

### What is added (this plan)

- Unsloth Studio, user-installed by its official installer into `~/.local/share/unsloth-studio`
  (the venv holds Python 3.13, the CUDA torch wheels and Unsloth — about 10 GB), behind a Nix
  launcher that supplies what a NixOS box needs: `libcuda`, `libstdc++`, `TRITON_LIBCUDA_PATH`,
  `HF_TOKEN`.
- `unsloth-studio-install` (the official installer with the right variables), `unsloth-studio`
  (start, or `gpu-check`), an app-menu entry.

### What is not needed — and the removal candidates (nothing removed today)

- Not needed on NixOS: a CUDA toolkit / nvcc (the wheels bundle CUDA; only the driver's
  `libcuda.so.1` matters, at `/run/opengl-driver/lib`); pip; a global Python toolchain; the flatpak
  `ai.unsloth.studio` (a community package); the installer's own systemd unit
  (`UNSLOTH_INSTALL_SYSTEMD`); its `.desktop` file and rc-file PATH edit — those would fail here
  anyway, `~/.bashrc` and `~/.profile` are read-only store links.
- Candidates, for the user to decide later (sizes of 2026-12-28):
  - `/mnt/INLAND-500GB/tune-models/.cache/{smoke-run-1-lr0,smoke-run-2-pre-review,ollama-test,ollama-test-run1}`
    — 11.6 G of the 2026-12-12 smoke runs. The sibling `.cache/huggingface` (2.9 G,
    `unsloth/Qwen2.5-1.5B-Instruct`) is worth keeping: the first Studio run can point at it.
  - `/mnt/INLAND-500GB/stata-models/` — empty; a typo of `Strata-Models/`.
  - `/mnt/INLAND-500GB/nikos/` — 38 G, an old copy of `$HOME` dated 2026-07-25 (`.bash_history`,
    `.claude.json`, `.config`, …): not training, and sensitive; worth a look of its own.
- Nothing in the flake is training-redundant. `modules/apps/hashcat.nix` (CUDA) is unrelated to
  training and stays.

### Zero → hero, in Studio's own terms

- Day 0 — `unsloth-studio gpu-check`: six PASS lines (torch is a CUDA build, `libcuda.so.1` loads,
  the device answers, bf16 matmul, Triton JIT, torch.compile).
- Day 1 — a first QLoRA on `unsloth/Qwen2.5-1.5B-Instruct` (1.5 B fits in 16 GB many times over)
  with Studio's defaults: 60 steps, LR 2e-4, LoRA rank 16 / alpha 32, batch 4 × 8, context 2048.
  Dataset: the qwen2.5 project's `data/network_sample.jsonl`, loaded as a local file (alpaca,
  sharegpt and chatml are detected). A 60-step run takes minutes — the point is to watch the loss
  go down and the live charts move.
- Day 2 — a real dataset: Studio's Data Recipes (PDF / DOCX / TXT / MD → a dataset), the model's
  chat template, loss on the assistant's turns only.
- Day 3 — preference and reasoning methods: DPO / ORPO / KTO, then GRPO; a full fine-tune only for
  models up to about 2 B on 16 GB.
- Day 4 — export: merged model or LoRA → GGUF (Studio ships llama.cpp) → `just ollama-import` in
  the qwen2.5 project → Ollama → OpenCode through the gateway.
- Day 5 — the `#llm` template when the UI is not enough: your own `train.py`, every
  hyper-parameter, the same GPU check.

### Decisions (the user's, 2026-12-28)

1. Run mode: on demand — `unsloth-studio` in a terminal; no service at boot.
2. Cleanups: inventory only; nothing is removed.
3. Python for Studio's venv: the installer's default (3.13).
4. An app-menu entry: yes, built by Nix.
5. The user runs the official installer after `omni-apply`, through a Nix helper.
6. Back-porting `HF_HOME` / `LLAMA_CPP_SRC` into `templates/llm` is a separate plan (open item R2
   in the ledger above).

The builder's, as reversible module options: the Studio home `~/.local/share/unsloth-studio`
(mirrors `~/.local/share/strata`); the model cache at Studio's default `~/.cache/huggingface` (on
`/`, 1.5 T free), with `hfHome` to move it.

### What the installer does — verified in its source (install.sh, main, 9118 lines)

- Install dir: `UNSLOTH_STUDIO_HOME` > `STUDIO_HOME` > `UNSLOTH_HOME/studio` > `~/.unsloth/studio`.
  With the override set (lines 648–659, "env-override mode") the dir is created, the data dir is
  `$STUDIO_HOME/share`, the shim goes to `$STUDIO_HOME/bin`, and there is **no `.desktop` and no
  rc-file edit** (8936) — what this machine wants: the rc files are read-only and the entry point
  is the Nix wrapper. The venv is `$STUDIO_HOME/unsloth_studio` (1027); the binary
  `$VENV_DIR/bin/unsloth`.
- `share/studio.conf` (2083–2111) is what the vendor launcher sources before its final
  `exec "$UNSLOTH_EXE" studio -p PORT` (2037): `UNSLOTH_EXE`, `STUDIO_INSTALL_ID_FILE`,
  `export UNSLOTH_STUDIO_HOME=…`, and `UNSLOTH_LLAMA_CPP_PATH=$STUDIO_HOME/llama.cpp` when unset.
  The wrapper sources the same file, so it stays aligned without the launcher's lock and health
  wait.
- Dependencies (3078–3079, 3160–3172): a normal install "needs no compiler and no git — it uses
  prebuilt binaries and wheels only"; a missing cmake is fine ("using prebuilt llama.cpp — Not
  required to run: Unsloth downloads a prebuilt inference engine"); without git "the triton
  kernels training speedup is skipped" (git is global here). A cmake on PATH starts a llama.cpp
  source build that needs nvcc — so the installer helper keeps cmake and compilers off PATH.
- uv (3980–4040): a non-astral `uv` on PATH is "foreign", so the installer puts astral's pinned uv
  into `$STUDIO_HOME/uv` (sha256-checked); nixpkgs' uv is untouched. A `python3` on PATH serves
  only as a probe and unzip fallback (2719, 2809, 3778); the venv's Python comes from uv:
  `UNSLOTH_PYTHON` when given, else 3.13 (3.12 only on Intel Macs; 2614–2620).
- `UNSLOTH_SKIP_AUTOSTART=1` keeps the installer from starting the server;
  `UNSLOTH_INSTALL_SYSTEMD` would install `unsloth-studio.service` — not used.

## Inputs / outputs and an example

- In: `~/.config/secrets/hf_token`; the official installer, `https://unsloth.ai/install.sh`; the
  driver's `/run/opengl-driver/lib`; `templates/llm/scripts/gpu_check.py` (reused as it is — it
  imports only `ctypes`, `sys`, `time`, `torch`, `triton`).
- Out: three new paths in the user profile — `unsloth-studio`, `unsloth-studio-install`,
  `share/applications/unsloth-studio.desktop`. After the user's install:
  `~/.local/share/unsloth-studio/{unsloth_studio,uv,share,bin,llama.cpp}`.
- Example:

  ```
  $ unsloth-studio
  unsloth-studio: not installed at /home/nikos/.local/share/unsloth-studio/unsloth_studio/bin/unsloth
    install it with: unsloth-studio-install
  $ echo $?
  127
  $ unsloth-studio-install       # after omni-apply: astral's uv, Python 3.13, the CUDA wheels (~10 GB)
  $ unsloth-studio gpu-check
  PASS  torch import   torch 2.x+cu…, kernels: …
  PASS  driver library libcuda.so.1 loads
  PASS  device         NVIDIA GeForce RTX 5080, 15.9x GiB total, 14.xx GiB free
  PASS  bf16 matmul    …
  PASS  triton jit     vector add compiled and ran (triton 3.x)
  PASS  torch.compile  inductor kernel generated and ran
  $ unsloth-studio               # http://127.0.0.1:8888 → create a password
  ```

## Acceptance criteria

- [x] A1 `home/unsloth.nix` is its own file, imported once and enabled in `home/default.nix`;
  `programs.unsloth-studio` is `lib.mkEnableOption` + `lib.mkIf`, like `programs.strata`.
- [x] A2 Before the install, `unsloth-studio` exits 127 with a hint naming `unsloth-studio-install`.
  After it, the wrapper exports exactly what the venv needs on NixOS (`UNSLOTH_STUDIO_HOME`,
  `UNSLOTH_LLAMA_CPP_PATH`, `TRITON_LIBCUDA_PATH`, `LD_LIBRARY_PATH` with the driver and
  `libstdc++`, `HF_TOKEN` when the secret exists and the variable is unset, `SSL_CERT_FILE` —
  step 4) and execs the venv's `unsloth studio -p <port>`. — 2026-12-28: both halves hold — the
  before-install one on the built script, the after-install one by an xtrace of the built launcher
  against the installed venv (`exec …/unsloth_studio/bin/unsloth studio -p 8888 --help`, exit 0).
- [x] A3 `unsloth-studio gpu-check` runs `templates/llm/scripts/gpu_check.py` with the venv's Python
  under that same env — six PASS lines on the user's machine. — 2026-12-28, run by the builder on
  the installed venv (the first installer run): six PASS in 21 s — torch 2.11.0+cu130 with sm_120
  kernels, `libcuda.so.1` loads, RTX 5080 with 13.75 GiB free, bf16 8192² matmul at 111 TFLOPS,
  Triton 3.6.0 JIT, torch.compile.
- [ ] A4 `unsloth-studio-install` runs the official installer as the user (refuses root) with
  `UNSLOTH_STUDIO_HOME`, `UNSLOTH_LLAMA_CPP_PATH`, `UNSLOTH_SKIP_AUTOSTART=1`, `UV_HTTP_TIMEOUT=600`,
  `SSL_CERT_FILE` (step 4), `LD_LIBRARY_PATH` (step 5), with no cmake or compiler on PATH; the rc
  files and `~/.local/share/applications` are untouched, and nothing lands under `~/.unsloth`.
  — 2026-12-28, the first run: the containment half holds (env-override mode, "no rc-file append",
  no vendor `.desktop`, `~/.unsloth` absent, 6.8 GB inside the Studio home); it ended "limited",
  exit 1, for the CA bundle. The second run, after step 4: the containment half holds again and
  every download passed (SHA-256 verified), and it ended "limited" on the engines' missing
  libraries (step 5). The third run that finishes it is the user's.
- [ ] A5 The app-menu entry "Unsloth Studio" opens ghostty on the wrapper and keeps the window open
  after it exits — the first click, before the install, shows the hint instead of flashing shut.
  — 2026-12-28: the built `Exec` names ghostty and the helper; the helper's exit-127 path prints
  the hint and the status line. The click itself is the user's.
- [x] A6 No torch, Python or Unsloth package from nixpkgs; no secret in the store.
- [x] A7 The gate passes; the closure adds only the wrappers, the desktop entry and what they need
  (a C compiler and make for Triton JIT — scoped to the wrapper; ghostty is already in the
  closure); nothing is removed. — 2026-12-28: `stdenv.cc` was already in the system closure; the
  growth is `gnumake` plus the four derivations.
- [x] A8 `CLAUDE.md` lists the file; the inventory is in this section, for the archive.

## Files to touch

| File | Change |
|---|---|
| `home/unsloth.nix` | new: `programs.unsloth-studio` — the options, the `unsloth-studio` wrapper, `unsloth-studio-install`, the desktop entry |
| `home/default.nix` | `./unsloth.nix` in `imports` (a `★` comment); `programs.unsloth-studio.enable = true;` with a comment block |
| `CLAUDE.md` | a file-map row after `home/strata.nix` (line 77); `unsloth.nix` in the two `home/` lists (lines 112 and 125) |
| `PLAN.md` | this section; open item R2 in the ledger |

## Conventions

- The style of `home/strata.nix`: a banner header that says what the flake owns and what the
  installer owns, with the verified source lines and the date; `# ====` section comments;
  `pkgs.writeShellApplication` (shellcheck runs at build, so `nix flake check` proves the scripts);
  options typed with `lib.types.…` (`port` is `lib.types.ints.between 1 65535`, as
  `programs.strata.port`); `config = lib.mkIf cfg.enable { home.packages = [ … ]; }`.
- The env rules of `templates/llm/flake.nix`, which the qwen2.5 project proved on this GPU:
  `TRITON_LIBCUDA_PATH=/run/opengl-driver/lib` (Triton looks for the driver through
  `/sbin/ldconfig`, absent on NixOS); `LD_LIBRARY_PATH=/run/opengl-driver/lib:<stdenv.cc.cc.lib>/lib`
  (the wheels `dlopen` `libcuda.so.1` and `libstdc++.so.6`); `UV_HTTP_TIMEOUT=600`; a C compiler
  and `make` on PATH (Triton builds every kernel launcher at run time). The wrapper scopes them to
  itself — never `home.sessionVariables`, for the reason in the header of `strata.nix`.
- The Strata split: the flake owns the entry points; the payload is installed by the vendor's
  installer, run by the user after `omni-apply`; a missing payload is exit 127 with a one-line
  hint, never a silent failure.
- Secrets: `~/.config/secrets/hf_token`, read with `tr -d '\n\r '`, only when the file is readable
  and `HF_TOKEN` is unset (the export of `programming.nix` is interactive-only — a desktop launch
  has none) and what the file holds is not empty; never in the store, never printed.
- Desktop entries as `modules/apps/file-manager.nix` and `home/artcraft/default.nix` build them:
  `pkgs.makeDesktopItem` with `exec = "${pkgs.ghostty}/bin/ghostty -e …"`, in `home.packages` (the
  per-user profile links `/share/applications`).
- Docs: `CLAUDE.md` is the file map. `README.md` and `DEV-ENVIRONMENTS.md` do not change (no
  template, no ingestion change).
- The gate after every flake step (CLAUDE.md, order 1–5). The builder stops before `omni-apply`
  and the commit.

## Steps

- [x] 1 — `home/unsloth.nix` (new, complete) and the two additions in `home/default.nix`.
  Verified 2026-12-28: gates 2–4 passed; every verify below held, except that the desktop file is
  found with `find -L` (plain `find` does not follow the result symlink). `excludeShellChecks =
  [ "SC1091" ]` on the launcher: build-time shellcheck refused to follow `. studio.conf`, a file
  the installer writes at run time. One `desktop-file-validate` hint — two main categories
  (`Development;Science`, the vendor's own list) — kept on purpose.
  Options: `enable`; `studioHome` (default `${config.home.homeDirectory}/.local/share/unsloth-studio`);
  `port` (default 8888); `hfHome` (`nullOr str`, default null → unset → Studio's
  `~/.cache/huggingface`). Derived: `venv = "${cfg.studioHome}/unsloth_studio"`,
  `exe = "${venv}/bin/unsloth"`.
  `unsloth-studio` (`runtimeInputs = [ pkgs.coreutils pkgs.stdenv.cc pkgs.gnumake ]`): the guard
  (exit 127 + the hint); source `$studioHome/share/studio.conf` when it is readable — read lines
  2074–2115 of the saved installer first and keep this only if the file holds nothing but
  assignments and exports; `export UNSLOTH_STUDIO_HOME`, `UNSLOTH_LLAMA_CPP_PATH` (if unset →
  `$studioHome/llama.cpp`), `TRITON_LIBCUDA_PATH`, the idempotent `LD_LIBRARY_PATH` (the `case` of
  `strata.nix`, one per directory since step 5), `HF_HOME` when `hfHome` is set, the guarded
  `HF_TOKEN`; a first argument
  `gpu-check` → `exec "$venv/bin/python" ${../templates/llm/scripts/gpu_check.py}`; anything else
  → `exec "$exe" studio -p ${toString cfg.port} "$@"`. The port comes from the option (a second
  `-p` on the command line would be a duplicate).
  `unsloth-studio-install` (`runtimeInputs = [ pkgs.bash pkgs.coreutils pkgs.curl pkgs.git ]`, `sh`
  included): refuse root;
  `mkdir -p` the home; export `UNSLOTH_STUDIO_HOME`, `UNSLOTH_LLAMA_CPP_PATH="$studioHome/llama.cpp"`
  (so the prebuilt engine lands inside it, not under `~/.unsloth`), `UNSLOTH_SKIP_AUTOSTART=1`,
  `UV_HTTP_TIMEOUT=600`; a comment on why cmake and compilers stay off PATH;
  `curl -fsSL https://unsloth.ai/install.sh | sh`; then the two next commands. The caller's
  environment passes through (`UNSLOTH_PYTHON`, …).
  Desktop: `unsloth-studio-desktop` (`writeShellApplication`, `runtimeInputs = [ pkgs.coreutils ]`):
  `_status=0; "$wrapper" "$@" || _status=$?`; print the status when it is not 0;
  `read -r -p "Press Enter to close this window…" _ || true`; `exit "$_status"`. Then
  `pkgs.makeDesktopItem { name = "unsloth-studio"; desktopName = "Unsloth Studio"; comment = "Fine-tune
  local LLMs in the browser (on demand)"; exec = "${pkgs.ghostty}/bin/ghostty -e
  ${unslothStudioDesktop}/bin/unsloth-studio-desktop"; categories = [ "Development" "Science" ]; }`
  — no icon (the vendor's lives in the venv, after the install).
  In `home/default.nix`: `./unsloth.nix # ★ Unsloth Studio — launcher + installer helper + app-menu entry (programs.unsloth-studio)`
  after `./strata.nix`; `programs.unsloth-studio.enable = true;` with a short comment block after
  the Strata one.
  - verify: gate 2 → `all checks passed!`; gate 3 into `/tmp/opencode/unsloth/result`;
    `ls $(nix eval --raw .#nixosConfigurations.nixos-btw.pkgs.stdenv.cc)/bin | grep -cx 'cc\|ld\|as'` → 3
    (else add `pkgs.binutils` after `pkgs.stdenv.cc`);
    `nix-store -qR /tmp/opencode/unsloth/result | grep -c unsloth-studio` → ≥ 3;
    `find /tmp/opencode/unsloth/result -name unsloth-studio.desktop` → one hit, its `Exec` naming
    ghostty; `/tmp/opencode/unsloth/result/etc/profiles/per-user/nikos/bin/unsloth-studio; echo $?`
    → the two hint lines and `127`; gate 4 — added: the three derivations, `stdenv.cc`, `gnumake`;
    removed: nothing.
- [x] 2 — `CLAUDE.md`: the file-map row after `home/strata.nix`; `unsloth.nix` in the `home/`
  siblings list of layer 3 and as a bullet after the `strata.nix` one.
  - verify: gate 2; `grep -n 'unsloth' CLAUDE.md` → the three places;
    `for p in $(grep -o 'home/[a-z-]*\.nix' CLAUDE.md | sort -u); do test -e "$p" || echo "MISSING $p"; done`
    → nothing.
- [x] 3 — The reviewer on `git -C ~/.omni-nix diff --cached` (gate 5), then the report. The builder
  stops here.
  - Reviewed 2026-12-28: no blockers, no should-fix. Four nits applied: `pkgs.bash` in the
    install helper's `runtimeInputs` (the installer is a POSIX script run through `sh`),
    `HF_TOKEN` exported only when the file holds one, the `./unsloth.nix` import comment aligned
    with the other `★` lines, and the `CLAUDE.md` sentence about cmake hedged. Gates 2–4 re-run
    on the final tree → `all checks passed!`, toplevel built, closure diff unchanged in
    substance (the four derivations + `gnumake`; nothing removed).
- [x] 4 — After the first installer run (2026-12-28): the CA bundle. The run ended "limited:
  Unsloth optimized llama.cpp unavailable", exit 1 — every urllib call of the venv's Python
  failed with CERTIFICATE_VERIFY_FAILED (the prebuilt llama.cpp, whisper.cpp and audio.cpp were
  skipped), while curl, uv and requests were fine: they find the bundle themselves. uv's
  python-build-standalone looks for `/etc/ssl/cert.pem`, which NixOS has not, and neither NixOS
  nor the shell sets `SSL_CERT_FILE` (proven: the same Python gets 200 with the variable).
  Fix in `home/unsloth.nix`: `SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt` (kept when already
  set) in both wrappers. Also `pkgs.bubblewrap` in the launcher's `runtimeInputs` — Studio asked
  for it at run time (its agent sandboxes its tool calls with `bwrap`; the install helper stays
  without one) and the user chose to add it. Its trust check accepts the store path
  (`sandbox_linux.py` 177-211: root-owned, `/nix/store` sticky); it runs unprivileged here (user
  namespaces on). FFmpeg (torchcodec, video models): not added — the user's choice. `CLAUDE.md`
  follows.
  - verify: gate 2; gate 3; `grep -n SSL_CERT_FILE` on the built `unsloth-studio` and
    `unsloth-studio-install` → one line each; `nix-store -qR result | grep -c bubblewrap` → 1;
    `bash -x <built launcher> --help 2>&1 | grep -E '^\+ (export (SSL_CERT_FILE|PATH)=|exec)'`
    → `SSL_CERT_FILE=/etc/ssl/certs/ca-certificates.crt` and a PATH with `bubblewrap-0.13.1/bin`,
    then `exec …/unsloth_studio/bin/unsloth studio -p 8888 --help`, exit 0 (the pattern is
    narrowed on purpose — a bare `export` pattern would print the expanded `HF_TOKEN`); gate 4.
  - Verified 2026-12-28: all of it. Against the running system the diff is the four rebuilt
    derivations only — `bubblewrap-0.13.1` was already in the closure. The installer re-run that
    proves the downloads is the user's (`unsloth-studio-install`, then
    `unsloth-studio verify-install`).
- [x] 5 — After the second installer run (2026-12-28): the engines' libraries. The downloads now
  passed (the llama.cpp source, 17 MB, and its `cuda13-newer` 410 MB and `cuda13-portable` 565 MB
  bundles, SHA-256 verified) and the prebuilt install failed at its preflight: `llama-server:
  missing=libstdc++.so.6,libssl.so.3,libcrypto.so.3` → "falling back to source build" →
  "llama.cpp skipped (cmake not found)"; whisper.cpp (paired to the installed llama.cpp release)
  and audio.cpp (its `audiocpp_server` needs `libcuda.so.1`) failed the same way. Those are
  ordinary Linux binaries, and their preflight — `ldd` for llama.cpp, a `--help` launch for the
  other two — and their run time need the driver's `libcuda.so.1`, a `libstdc++.so.6` and —
  llama.cpp — `libssl.so.3`/`libcrypto.so.3`, none of which NixOS exposes globally; the preflight
  inherits the caller's `LD_LIBRARY_PATH` (`install_llama_prebuilt.py` `binary_env` 6359-6378,
  `install_audio_cpp_prebuilt.py` `_loader_env` 1122-1131, `install_whisper_prebuilt.py`
  `_validate_staged_server` 736-761; `backend/utils/prebuilt/child_env.py` scrubs secret-looking
  names only, so the engines inherit it at run time too). Proven on the downloaded bundles: with
  the bundle's dirs alone `ldd llama-server` reports exactly those three; with
  `/run/opengl-driver/lib`, the nixpkgs `gcc-16.2.0-lib/lib` and `openssl-3.5.9/lib` added,
  nothing is missing and `llama-server --version` prints `1.2.0-dev (build 13729)`;
  `audiocpp_server` goes from "libcuda.so.1 not found" to its usage. Fix in `home/unsloth.nix`:
  the library directories both wrappers put on `LD_LIBRARY_PATH` are now one list,
  `engineLibDirs` — `/run/opengl-driver/lib`, `<stdenv.cc.cc.lib>/lib`, `<openssl.out>/lib` (the
  launcher had the first two, the install helper had none; openssl is the build curl and node
  already load, so it shadows nothing) — each added only when the caller's path lacks it, in one
  `for` loop per wrapper (before the review: a single guard keyed on the driver dir, which a
  `#llm` shell's path already carries — it would have skipped openssl). Side effect: the torch
  inside the setup should now see the GPU (in the second run it logged
  `torch.cuda.is_available() returned False` and fell back to its normal selection — still the
  right bundle for sm_120). `CLAUDE.md` follows.
  - verify: gate 2; gate 3; `grep -c 'for _dir in'` on the built `unsloth-studio` and
    `unsloth-studio-install` → 1 each, that line naming `openssl-3.5.9/lib`, `gcc-16.2.0-lib/lib`
    and `/run/opengl-driver/lib` in this order (the loop prepends, so it runs the list in
    reverse); with the caller's `LD_LIBRARY_PATH` empty the loop yields
    `/run/opengl-driver/lib:<gcc>/lib:<openssl>/lib`, and with a `#llm`-style path
    (`/run/opengl-driver/lib:<gcc>/lib`) already set it adds openssl once and nothing twice; that
    value in front of the extracted bundle's dirs → `ldd llama-server | grep -c 'not found'` → 0,
    and `audiocpp_server --help` prints its usage; gate 4.
  - Verified 2026-12-28 (after the review fix): all of it. Gate 2 `all checks passed!`; gate 3
    exit 0; one `for _dir in` line in each built wrapper (the launcher line 36, the install helper
    line 45), naming `openssl-3.5.9/lib`, `gcc-16.2.0-lib/lib`, `/run/opengl-driver/lib` in that
    order. The loop, run alone: an empty caller path yields
    `/run/opengl-driver/lib:<gcc>/lib:<openssl>/lib`; a `#llm`-style path (`driver:<gcc>`) gains
    openssl and nothing twice (each of the three once). On the extracted bundles with that value in
    front: `ldd llama-server` 11 `not found` → 0 and `llama-server --version` → `1.2.0-dev (build
    13729, commit e555b548a)`, exit 0; `audiocpp_server --help` exit 127 (`libcuda.so.1`) → its
    usage. Gate 4: the four rebuilt derivations + the regenerated system paths only —
    `openssl-3.5.9` and `gcc-16.2.0-lib` were already in the running system's closure.

## Tests / verification

- The gate (2–5) after each flake step, with the commands above.
- Before the install: the wrapper's exit-127 path; the desktop file's `Exec`; no path under
  `~/.unsloth`, `~/.local/bin` or `~/.local/share/applications` is written by the flake.
- After the install (the user's): A3's six PASS lines (`unsloth-studio gpu-check | grep -c '^PASS'`
  → 6); `ss -ltn | grep ':8888'` → `127.0.0.1:8888` while `unsloth-studio` runs; a 60-step QLoRA on
  `unsloth/Qwen2.5-1.5B-Instruct` reaches "completed" in the UI.

## Out of scope

- Any removal on disk (the user's choice today); the old `$HOME` copy on INLAND deserves its own
  look.
- The template back-port (`HF_HOME`, `LLAMA_CPP_SRC`) — open item R2, its own plan.
- A systemd unit for Studio (the installer's or ours); `--secure` (a Cloudflare tunnel); exposing
  Studio on the LAN.
- Strata, llm-gateway and the Ollama configuration; Unsloth Desktop (the `.deb` / Tauri app); the
  flatpak.

## Risks / open questions

- NixOS is not a distro the installer supports: its apt-get branch is skipped (fine) and astral's uv
  runs through nix-ld (on). The installer probes the NVIDIA libraries with whatever `python3` is
  on PATH (2719, 2809). If it picks the wrong wheel family, the escape hatches are
  `UNSLOTH_NVIDIA_LIBRARY_PROBE=0` and `UNSLOTH_TORCH_INDEX_URL`. — 2026-12-28, after the first
  run: the probe was right (torch 2.11.0+cu130, sm_120 kernels); what NixOS did break was the venv
  Python's CA bundle — step 4. The same gap applies to `urllib` in the `#llm` shell (requests and
  certifi are unaffected): a line for R2, not this plan. — After the second run: the prebuilt
  engines are ordinary Linux binaries whose libraries (`libcuda`, `libstdc++`, openssl) NixOS
  exposes nowhere globally — step 5 puts that directory list on `LD_LIBRARY_PATH` in both wrappers
  (the launcher's list gained openssl; the install helper had none).
  Should a later engine need more, the pattern is the same directory list; the fallback is the
  "limited" install (everything but GGUF inference works, per `setup.sh`).
- Triton JIT inside Studio's venv, against a uv Python with the Nix `cc` wrapper: the `#llm`
  project proved the same env on this GPU; `gpu-check` is the proof for Studio's venv.
- The vendor launcher (`share/launch-studio.sh`) is bypassed. The wrapper sets the same variables
  and sources the same `studio.conf`; what it skips is the lock and health wait. Should a later
  installer move things, the wrapper's fallbacks (the derived `exe`, `$studioHome/llama.cpp`) hold.
- The installer is a moving URL. To pin a version:
  `uv pip install --python "$studioHome/unsloth_studio/bin/python" --reinstall --no-deps "unsloth==VERSION"`.
- The closure grows by a C compiler and make — scoped to the wrapper. Measured 2026-12-28: the
  compiler (`stdenv.cc`) was already in the system closure; only `gnumake` (~1 MiB) and the scripts
  are new.
- Port 8888 is free today; `programs.unsloth-studio.port` moves it.
- The first run downloads about 10 GB into `~/.local/share/unsloth-studio` (1.5 T free), and
  models go to `~/.cache/huggingface` on `/` — INLAND is not used unless `hfHome` says so.
- `~/.cache/uv` is shared by nixpkgs' uv 0.13.10 and Studio's astral uv 0.13.5. The cache format
  is versioned; `UNSLOTH_ISOLATE_UV_CACHE` exists should a conflict show.
- Open question: does `unsloth studio` open the browser by itself? (`UNSLOTH_SKIP_AUTOSTART` is an
  installer option.) The first run answers it; the URL is printed either way.

## After the plan (user)

- [ ] `omni-apply` — again, for steps 4 and 5 (the first switch, 2026-12-28, carried steps 1–3;
  the second, step 4).
- [ ] `unsloth-studio-install` — about 10 GB: astral's uv, Python 3.13, the CUDA torch wheels,
  Unsloth. It ends without starting anything. — 2026-12-28, first run: venv, torch 2.11.0+cu130,
  unsloth 2026.12.17 and 18/18 dependencies in place (6.8 GB); the prebuilt llama.cpp, whisper.cpp
  and audio.cpp failed on the missing CA bundle (step 4). Second run, after step 4: every download
  passed, the engines failed on their missing libraries (step 5). Re-run it after the switch — the
  wheels and both llama.cpp bundles come from Studio's own caches, so little downloads; whisper.cpp
  installs only after llama.cpp (it is paired to the installed release); `UNSLOTH_VERBOSE=1` in
  front of the command keeps the engine logs (`setup.sh` deletes them otherwise).
- [ ] `unsloth-studio verify-install` — the installer's own check that the dependency install
  completed; the "limited" line must be gone.
- [ ] `unsloth-studio gpu-check` — six PASS lines. Run by the builder 2026-12-28 on the installed
  venv (A3); tick it after a re-check following the installer re-run.
- [ ] `unsloth-studio` → http://127.0.0.1:8888 → create the password. `HF_TOKEN` is passed from the
  secret; Settings → General is where a gated model would want it.
- [ ] Day 1: Train → `unsloth/Qwen2.5-1.5B-Instruct` (downloaded once to `~/.cache/huggingface`,
  about 3 GB — or add `/mnt/INLAND-500GB/tune-models/.cache/huggingface` as a custom folder in the
  picker) → dataset
  `/mnt/INLAND-500GB/tune-models/qwen2.5_1.5b/data/network_sample.jsonl` → the defaults, 60
  steps → Run.
- [ ] The app-menu entry "Unsloth Studio", once: a ghostty window, and it stays open after Ctrl-C.
- [ ] Commit this plan's files (by path — `home/artcraft/versions.json` is not among them).
- [ ] Move this section to `docs/plan-archive.md` when done; open item R2 stays in the ledger.

---

# PLAN — `hf` on PATH and the Hugging Face cache on INLAND (`nixos-btw`)

Status: **built, verified and reviewed — awaiting the user's `omni-apply` and the commit**
(2026-12-28). Steps 1–3 done in the session that wrote it; gates 2–5 passed on the staged tree
(review: no blockers, two should-fix and two nits applied). The download of `Qwen/Qwen3-8B` was
run the same day by the builder, ahead of the switch, and finished (`download exit: 0`, 16 GB —
see Tests).

Date: 2026-12-28
Session scope: the `hf` CLI, the cache location for the whole session, Studio on the same path.

## Goal

- `hf download <repo>` works from any new terminal with no `pip install` and no flags, and lands
  on `/mnt/INLAND-500GB/hugging_face`.
- One Hugging Face cache for everything that does not set its own `HF_HOME`: the `hf` CLI, Studio,
  transformers/unsloth inside the `#llm` template shells.
- The directory stays `nikos:users` `0755` — it is already (checked 2026-12-28); nothing on disk
  is chowned or moved.

## Inputs / outputs and an example

- In: `hf download Qwen/Qwen3-8B`
- Out: `/mnt/INLAND-500GB/hugging_face/hub/models--Qwen--Qwen3-8B/snapshots/<revision>/` (the
  path is printed at the end); Studio's model picker lists it under the HF cache. A plain folder
  stays one flag away: `hf download Qwen/Qwen3-8B --local-dir /mnt/INLAND-500GB/hugging_face/Qwen3-8B`.

## Background (2026-12-28)

- No `hf` on PATH. Studio's venv carries `hf` and `huggingface-cli` (huggingface_hub 1.33.0), but
  that is the installer's payload, not a system tool. nixpkgs 26.11 has
  `python3Packages.huggingface-hub` 2.4.0 (no top-level `huggingface-hub` attribute): built to
  `/tmp/opencode/hf/pkg` — `bin/hf`, closure 277 MiB including `hf-xet` 1.8.0, `hf --help` runs.
  The page's `pip install -U huggingface_hub` is the Ubuntu way; here a global CLI is a nixpkgs
  package in `modules/apps/ai-tools/` (the uv/jq/yq pattern) and pip is never used globally.
- `/mnt/INLAND-500GB`: ext4 (`rw,relatime`), its root is `nikos:users` `0755` — so the directory
  needed no sudo, and systemd-tmpfiles would refuse to manage anything under it (`ollama.nix`,
  trap 1) — nothing is declared for it; it is a data directory like `tune-models/`. It was empty
  when the download began; 225 G free.
- `HF_HOME` is unset in the session today. Nothing to migrate — but not because the default cache
  is empty (the inventory read it so): `~/.cache/huggingface` is a symlink made 2026-11-28 to
  `/mnt/INLAND-500GB/llm/cache/huggingface`, the llm-check workspace's cache (six models, 35 G;
  found 2026-12-28 after the review, while checking the download). It stays where it is; from the
  switch on, new downloads go to the new directory and the old models are no longer listed by
  `hf` or Studio — open item R3.
  `HF_TOKEN` is exported in interactive shells by `modules/apps/programming.nix` from
  `~/.config/secrets/hf_token` (gated repos; `Qwen/Qwen3-8B` is public and needs none).
  `programs.unsloth-studio.hfHome` exports `HF_HOME` in the launcher when set — it was null.
- The repo's `#llm` template exports no `HF_HOME`, so its projects inherit the session's; the
  qwen2.5 project exports its own and is unaffected.
- Trap — session variables reach a running session only after the next login. So the Studio
  launcher keeps its own explicit export (same path) and from now on respects an inherited
  `HF_HOME`; in a shell opened before the switch, `export HF_HOME=…` once or log in again.
- Trap — INLAND is a `nofail` mount. Unmounted, `HF_HOME` names a path that does not exist and
  `hf` tries to create it under the root filesystem's `/mnt/INLAND-500GB`: refused when that
  directory is root-owned, otherwise a download onto `/`. `findmnt -T /mnt/INLAND-500GB` when in
  doubt.
- `hf-xet` keeps its chunk cache under `$HF_HOME/xet` — on INLAND too, which is the point.

## Acceptance criteria

- [x] A1 On the built system, `result/sw/bin/hf` → `…-huggingface-hub-2.4.0/bin/hf`; `hf version`
  prints 2.4.0. (Live: `command -v hf` → `/run/current-system/sw/bin/hf` after `omni-apply` —
  the first box under "After the plan".)
  - 2026-12-28: `/tmp/opencode/hf-nix/result/sw/bin/hf` →
    `…-python3.14-huggingface-hub-2.4.0/bin/hf`, `hf version` → 2.4.0.
- [ ] A2 A new login shell: `echo $HF_HOME` → `/mnt/INLAND-500GB/hugging_face`.
  - 2026-12-28: the export is in the built `hm-session-vars.sh` (line 14); the live check is the
    user's — it needs `omni-apply` and a re-login (session variables are set at login).
- [x] A3 `hf download Qwen/Qwen3-8B` needs no flags; the files sit under
  `hugging_face/hub/models--Qwen--Qwen3-8B/`, owned by `nikos`, directories 755, files 644.
  - 2026-12-28: the download finished (`download exit: 0`, 16 GB) under that directory, everything
    `nikos:users`, directories 755, the small files 644. Two deviations from the wording, both
    expected: (1) it ran before the switch, with Studio's venv `hf`, so `HF_HOME=` and
    `SSL_CERT_FILE=` stood in front — after the re-login the nixpkgs `hf` and the session variable
    make it flagless; (2) huggingface_hub 1.33.0 keeps the large files (the five shards, the
    tokenizer) as symlinks into the shared store `hugging_face/hub/blobs/<2 hex>/<sha256>`, mode
    444 there — read-only by design (Tests).
- [x] A4 The built launcher exports `HF_HOME=/mnt/INLAND-500GB/hugging_face`, and keeps an
  inherited value.
  - 2026-12-28: built launcher line 50 `export HF_HOME="${HF_HOME:-/mnt/INLAND-500GB/hugging_face}"`;
    with `HF_HOME=/tmp/x` in front the masked xtrace shows `/tmp/x`, with nothing → INLAND.
- [ ] A5 Studio's model picker lists Qwen3-8B from the HF cache — the user's.
- [x] A6 Gate 4: the new closure entries are `huggingface-hub` and its Python dependencies only.
  - 2026-12-28: `huggingface-hub-2.4.0`, `hf-xet-1.8.0`, `tqdm-4.70.0`, `filelock-4.2.4`,
    `fsspec-2026.7.0` — 21 MB; python, requests and the rest were already in the closure; no
    package removed.
- [x] A7 `CLAUDE.md` names `hf` in the `ai-tools` lists and states the cache location.
  - 2026-12-28: lines 80, 97, 116, 127.
- [ ] A8 A flagged download writes nothing under `~/.cache/huggingface`.
  - 2026-12-28: the user's, after the re-login. Note that `~/.cache/huggingface` is a symlink to
    the old llm-check cache (Background) — a download that ignores `HF_HOME` would land there.

## Files to touch

| File | Change |
|---|---|
| `modules/apps/ai-tools/hf.nix` | new — the `hf` CLI from nixpkgs |
| `modules/apps/ai-tools/default.nix` | import it, with its comment line |
| `modules/apps/programming.nix` | `home.sessionVariables.HF_HOME` — the cache location |
| `home/unsloth.nix` | the launcher's `HF_HOME` becomes inherit-or-`hfHome`; the option text |
| `home/default.nix` | `programs.unsloth-studio.hfHome` — the same path |
| `CLAUDE.md` | the two `ai-tools` lists, the cache location |
| `PLAN.md` | this section |

## Conventions

- One file per CLI under `modules/apps/ai-tools/`, header banner as in `uv.nix`, imported in
  `default.nix` with a one-line comment.
- A machine-specific path is a plain string with a why-comment (`ollama.nix`, `strata.nix`); the
  same path in two files names the other in its comment.
- No nixfmt. Stage by path; `home/artcraft/versions.json` is the user's — never staged.

## Steps

#### 1. The CLI and the cache location
- [x] 1 — `ai-tools/hf.nix` and its import; `HF_HOME` in `programming.nix`; the launcher's export
  and the option text in `home/unsloth.nix`; `hfHome` in `home/default.nix`.
  - verify: gate 2; gate 3 (result in `/tmp/opencode/hf-nix/result`);
    `readlink -f /tmp/opencode/hf-nix/result/sw/bin/hf` → a store path ending
    `huggingface-hub-2.4.0/bin/hf`; the built launcher:
    `grep -n 'export HF_HOME' <launcher>` → one line, `${HF_HOME:-/mnt/INLAND-500GB/hugging_face}`
    rendered; `HF_HOME=/tmp/x bash -x <launcher> --help 2>&1 | grep '^\+ export HF_HOME='` →
    `/tmp/x` (masked grep, never a bare xtrace — the token); gate 4.
  - Verified 2026-12-28: all of it — `all checks passed!`, toplevel built (exit 0), `hf` →
    `python3.14-huggingface-hub-2.4.0/bin/hf`, launcher line 50 as above, the inherited value
    wins, gate 4 = the five Python paths of A6. Also a real `hf download Qwen/Qwen3-0.6B
    config.json` with the nixpkgs CLI into a temporary `HF_HOME`: `hub/models--Qwen--Qwen3-0.6B/
    snapshots/<rev>/config.json`, directories 755, files 644, owned by `nikos` (the temporary
    directory removed afterwards).

#### 2. Docs
- [x] 2 — `CLAUDE.md`: `hf` in both `ai-tools` lists; the cache location where `programming.nix`
  and `home/unsloth.nix` are described.
  - verify: gate 2; `grep -n 'hugging_face' CLAUDE.md` → at least the two places.
  - Verified 2026-12-28: `all checks passed!`; `hugging_face` / `hf` at lines 80, 97, 116, 127.

#### 3. Review
- [x] 3 — The reviewer on `git -C ~/.omni-nix diff --cached` (gate 5), then the report. The builder
  stops here.
  - Reviewed 2026-12-28: no blockers. Two should-fix (PLAN.md only), applied: A1 reworded to the
    built result with the live check under "After the plan" (it was ticked on a criterion only
    `omni-apply` can meet), and the step-1 verify line showed the Nix `''` escape as rendered
    output. Two nits, applied: the `CLAUDE.md` file-map row names the option (`hfHome`, not
    `HF_HOME`); the `hf.nix` header says the closure pulls in `hf-xet` (a dependency, not part of
    the derivation). Gates 2–4 re-run after the header edit. One finding by the builder after the
    review, PLAN.md only: `~/.cache/huggingface` is a symlink to the old llm-check cache (R3) —
    Background, A8, Out of scope and Risks say so now.

## Tests / verification

- The gates and the step verifies above.
- End to end: `Qwen/Qwen3-8B` download started 2026-12-28 by the builder with Studio's `hf` and
  `HF_HOME=/mnt/INLAND-500GB/hugging_face` (log `/tmp/opencode/hf/download-qwen3-8b.log`) — the
  location and the ownership are proven by that download; the switch then only adds the CLI and
  the session variable.
- Finished the same day: `download exit: 0`, 16 GB. The five safetensors shards (15.1 GB) and
  `tokenizer.json` are symlinks into a shared store, `hugging_face/hub/blobs/<2 hex>/<sha256>`
  (the layout of huggingface_hub 1.33.0, Studio's venv; mode 444 there, by design — the store is
  content-addressed and read-only); the small files are regular 644 in the model directory;
  everything `nikos:users`, directories 755. INLAND had 210 G free afterwards.

## Out of scope

- Folding `/mnt/INLAND-500GB/llm/cache/huggingface` (35 G) or
  `tune-models/.cache/huggingface` into the new cache — a copy or a symlink, the user's call
  (R3; the first is what `~/.cache/huggingface` still points at).
- `hf auth login` (the token already arrives as `HF_TOKEN`); the template back-port (open item R2).
- A Studio-side option for the chunk cache or `HF_HUB_ENABLE_HF_TRANSFER`.

## Risks / open questions

- Re-login needed before the session variable exists (the launcher covers Studio before that).
- INLAND unmounted → the trap in Background.
- `hf` 2.4.0 prints a "new version available" hint — cosmetic.
- Studio's huggingface_hub 1.33.0 and the CLI's 2.4.0 share the cache layout (unchanged for
  years) and lock their files; both write `hub/models--…` safely.
- `~/.cache/huggingface` is a symlink to the old llm-check cache, not a directory on `/` (found
  2026-12-28 after the review). The Studio instance running since before the switch reads it
  (no `HF_HOME` in its environment); started again through the launcher after the switch, it
  reads the new directory — the old models disappear from its picker until R3 is decided.

## After the plan (user)

- [ ] `omni-apply`, then log out and in (session variables): `command -v hf` →
  `/run/current-system/sw/bin/hf` (A1, live) and `echo $HF_HOME` → `/mnt/INLAND-500GB/hugging_face`
  (A2).
- [ ] More models: `hf download <repo>` from any new terminal. (`Qwen/Qwen3-8B` finished
  2026-12-28 — `download exit: 0`, 16 GB, checked by the builder; see Tests.)
- [ ] In Studio: the model picker shows Qwen3-8B under the HF cache (A5).
- [ ] Commit this plan's files by path; move this section to `docs/plan-archive.md` when done.

---

# PLAN — the new skills in the pipeline: plan seams, `PLAN.md` as the spec, third-party skills on record (`nixos-btw`)

Status: **built, verified and reviewed — awaiting the user's `omni-apply` and the commit**
(2026-12-29). Drafted at the owner's request after the `mattpocock/skills` install, in the session that did
the install; built the same day in the session that wrote it, on the owner's approval (steps 1–6). Gates 2–5
passed on the staged tree, twice — the second time after the review (no blockers; one should-fix applied: the
`AGENTS.md` bullet now starts with a verb; two nits — one verified in the velocity plugin, one no change).

Date: 2026-12-29
Session scope: four text files — `configs/opencode/prompts/plan.txt`, `configs/opencode/AGENTS.md`,
`configs/opencode/CONFIGURATION.md`, `CLEAN-INSTALL.md`. No Nix expression changes, no new dependency.

## Open questions

- None blocking. Approving this plan approves the two process decisions it makes: a test seam written in an
  approved step counts as the `tdd` confirmation, and `PLAN.md` — not an issue tracker — is the spec a review reads.

## Goal

- The seven skills installed from `mattpocock/skills` on 2026-12-29 (`tdd`, `code-review`, `diagnosing-bugs`,
  `grilling`, `grill-me`, `writing-for-agents`, `codebase-design`) run inside plan → build → review without
  stopping for something the pipeline can give up front.
- The third-party skills are on record — where they live, how they are updated, what they cost, the one audit
  caveat — and a clean install can restore them.

## Inputs / outputs and one example

- Input: the `plan` agent's prompt, the global rules file, the OpenCode configuration record, the
  clean-install guide. Output: four purely additive diffs (no existing line changes).
- Example of the wanted behaviour — a build asked to add a flag to a script:
  - Today: the step reads "add `--days` to `status`". The build loads `tdd`, which says "Test only at
    pre-agreed seams … confirm them with the user. No test is written at an unconfirmed seam", and stops
    to ask. A `code-review` run finds no issue tracker and says to tell the user to run
    `setup-matt-pocock-skills`.
  - After: the step reads "… — seam: `status --days 0` through `subprocess`, JSON on stdout". The approved
    plan is the confirmation, so the build writes the failing test at that seam and continues; the review
    takes the plan's acceptance criteria as its spec and never proposes an issue-tracker setup.

## Acceptance criteria

- [x] A1 — `plan.txt` tells the planner to name, for every behaviour-changing step, the test seam, and says why.
- [x] A2 — `AGENTS.md` states that the approved `PLAN.md` is the spec and that a seam named in a step is
  confirmed; the existing 16 bullets are unchanged (17 after, 0 lines removed).
- [x] A3 — `CONFIGURATION.md` §7 records the third-party skills (four sources, 22 names, install command,
  `@`-invocation, the manual-only `grill-me`, the excluded process skills, the `diagnosing-bugs` caveat,
  the token cost) and §8 has a row for updating them.
- [x] A4 — `CLEAN-INSTALL.md` backs up and restores `~/.agents/`, gives the from-scratch fallback per
  source, and has a checklist line.
- [x] A5 — gates 2–5 of `CLAUDE.md` "The check" pass on the staged tree.

## Background

- 2026-12-29: seven skills from `mattpocock/skills` (MIT, commit `558baad362`) were installed with the
  skills CLI into `~/.agents/skills/` — copies, not symlinks; not flake-managed; recorded in
  `~/.agents/.skill-lock.json`. `~/.agents/skills` went from 15 to 22 entries; `~/.config/opencode/skills`
  (10) and `~/.claude/skills` (23) did not change.
- Two of them stop and ask for something this pipeline can give up front:
  - `tdd` (`~/.agents/skills/tdd/SKILL.md`, "Seams: where tests go"): "Test only at pre-agreed seams. Before
    writing any test, write down the seams under test and confirm them with the user. No test is written at
    an unconfirmed seam." `prompts/plan.txt` never asks the planner for a seam today.
  - `code-review`: two axes in parallel — Standards and Spec — with the spec taken from "a path the user
    passed as an argument"; with no spec it says to tell the user to run `setup-matt-pocock-skills`, which
    writes `docs/agents/*`, ADR and glossary scaffolding into the repo — a process layer that competes
    with the `PLAN.md` ledger and the `plan`/`build`/`reviewer` agents.
- Deployment: `modules/apps/opencode.nix` copies `configs/opencode/AGENTS.md` (lines 712–713),
  `prompts/plan.txt` (724–725) and `CONFIGURATION.md` (716–719, to `~/.config/opencode/` and
  `~/.opencode/`) into the store; `plan.txt` is the `plan` agent's system prompt (`system =
  "{file:./prompts/plan.txt}"`, line 249). The deployed copies are store files, so other projects read
  the new text only after `omni-apply`.
- Audit record for the docs (Snyk page of `diagnosing-bugs`, audited 2026-12-22): W007 high — the skill has
  the agent show captured artifacts (HAR files, traces, logs) and redact secrets only after they are seen,
  so credential values can enter the model's context; W011 medium — indirect prompt injection through
  optional captured production artifacts (rated low). One 44-line bash template, no network, no `eval`,
  no `sudo`: an instruction-level caveat, not a payload.
- Cost (bar popup, `oc-ctl.py status`, 2026-12-29): the six model-invoked `mattpocock` descriptions are
  475 tokens per step (`code-review` 132, `codebase-design` 95, `diagnosing-bugs` 68, `grilling` 64,
  `tdd` 60, `writing-for-agents` 56); the whole catalog 2693 for 44 skills; `grill-me` is manual-only and
  costs nothing per step.

## Constraints

- Smallest change: every diff is additive; existing lines are not reflowed or reworded.
- Prompt and rules text stays plain text: no Markdown headings in `plan.txt`, bullets start with a verb in
  `AGENTS.md`.
- Nothing in the four files asks for `setup-matt-pocock-skills`, `triage`, `to-spec` or `to-tickets`.
- No skill is flake-managed here. (The per-file `xdg.configFile` pattern would drop sibling files such as
  `tdd/tests.md`; the per-skill-dir pattern would pin a repo that moves daily.)
- The skills CLI is named in documentation only. `npx skills` needs Node ≥ 22.20 (this machine: v24.22.3).
- Only a command verified in this repo, the skills CLI docs, or a read-only listing is written into
  `CLEAN-INSTALL.md`; anything else is left out and said so (step 4).

## Files to touch

| File | Change |
|---|---|
| `configs/opencode/prompts/plan.txt` | one bullet in step 3 (after the Checklist bullet): the test seam of every behaviour-changing step |
| `configs/opencode/AGENTS.md` | one bullet at the end of `## Rules`: the approved `PLAN.md` is the spec; a seam named in a step is confirmed |
| `configs/opencode/CONFIGURATION.md` | §7: a fourth bullet for the user-level third-party skills, with four sub-bullets; §8: one table row |
| `CLEAN-INSTALL.md` | §1: one backup-table row; §6: step 5 of the restore block + one verify bullet; §7: one checklist line |

## Conventions

Copied from existing code in this repo; nothing invented.

1. `prompts/plan.txt` is plain text: numbered steps; bullets indented 3 spaces with 5-space continuation
   lines; lines up to 80 columns (the longest today is 80); backticks for names; `—` for a dash.
2. `AGENTS.md` bullets start with a verb, continuation lines are indented 2 spaces, lines stay under 80
   columns. `## Rules` is the home of standing rules; its last bullet already names skills, so a rule that
   names `tdd` and `code-review` follows it.
3. `CONFIGURATION.md` §7 is a bullet list grouped by where a skill lives (Nix-managed, flake-pinned,
   rolling-main): bold lead-in, one long line per bullet, 2-space sub-bullets. §8 is a table
   `| Component | How to Update |`, one row per component, bold name first.
4. `CLEAN-INSTALL.md` §1 is the backup table `| Back up | From | Why |`; §6 is one numbered `bash` block
   with a comment per step (`# N. …`) and the secrets step's `mkdir -p … && cp -r <src>/. <dst>/` shape;
   then a bold-led verify bullet list; §7 is a `- [ ]` checklist.
5. The gate is `CLAUDE.md` "The check" steps 1–5 with the velocity override. Text-only changes are
   checked structurally (`rg -n`, `rg -c`, `awk 'length > …'`, `git diff --numstat`); the evaluation and
   build steps prove the tree still evaluates and show the new store paths.
6. A step that passes gets its box ticked and a `— <date>: <result>` line under its `verify` line.

## Steps

#### 1. `plan.txt` — the planner writes the test seam

- [x] 1 In `configs/opencode/prompts/plan.txt`, after the Checklist bullet (the lines ending `verify` /
  `command.`), add this bullet — 3-space indent, 5-space continuation:
  ```
     - For each step that changes behaviour, the test seam: the function,
       command or request through which a test observes the change. The `tdd`
       skill tests only at seams the user confirmed, and approving this plan
       is that confirmation; load `codebase-design` when where the seam sits
       is itself the question.
  ```
- verify: `rg -c 'test seam' configs/opencode/prompts/plan.txt` → `1`
- verify: `awk 'length > 80' configs/opencode/prompts/plan.txt` → no output
- verify: `git -C ~/.omni-nix diff --numstat -- configs/opencode/prompts/plan.txt` → `5` added, `0` removed
  — 2026-12-29: `1`; no line over 80 columns; numstat `5 0`.

#### 2. `AGENTS.md` — the plan is the spec, its seams are confirmed

- [x] 2 In `configs/opencode/AGENTS.md`, after the last line of `## Rules` (`  procedures.`), add:
  ```
  - Treat the approved `PLAN.md` as the spec: a `code-review` takes its
    acceptance criteria as the Spec axis and never asks for an issue tracker,
    and a test seam named in a step is confirmed — the `tdd` skill does not
    stop the build to ask again.
  ```
- verify: `rg -c '^- ' configs/opencode/AGENTS.md` → `17` (16 today)
- verify: `rg -n 'as the spec' configs/opencode/AGENTS.md` → line 35; `awk 'length > 80'` on the file → no output
- verify: `git -C ~/.omni-nix diff --numstat -- configs/opencode/AGENTS.md` → `4` added, `0` removed
  — 2026-12-29: 17 bullets; `as the spec` at line 35; no line over 80 columns; numstat `4 0`. Re-worded
    verb-first after the review (it read "The approved `PLAN.md` is the spec"); this block and the verify
    line were updated to match.

#### 3. `CONFIGURATION.md` — the third-party skills on record

- [x] 3a In `configs/opencode/CONFIGURATION.md` §7, after the `fireworks-tech-graph` sub-bullet (the last
  line before the `---`), add the bullet and its four sub-bullets:
  ```
  - **User-level third-party skills (`~/.agents/skills/`, not in the flake):** installed with the skills CLI — `npx skills add <owner/repo> -g -a opencode -y --skill <names…>`; `-a opencode -g` targets `~/.agents/skills/` itself, so no extra symlinks — and recorded in `~/.agents/.skill-lock.json`, the live inventory (what follows is a snapshot). OpenCode discovers the dir as a compat path (after `~/.claude/skills`, before `~/.config/opencode/skills`) and reloads skills live: no rebuild, no restart. Snapshot 2026-12-29, 22 skills from four sources: `JuliusBrussee/caveman` — `caveman`, `caveman-commit`, `caveman-compress`, `caveman-help`, `caveman-review`, `investigate-first`, `lean-build`, `megacave`, `migration`, `safe-refactor`, `surgical-patch`, `ultracave`; `archify.si` — `archify`, `archify-pr`; `vercel-labs/skills` — `find-skills`; `mattpocock/skills` — `code-review`, `codebase-design`, `diagnosing-bugs`, `grilling`, `grill-me`, `tdd`, `writing-for-agents`.
    - Invoke with `@<name>` (`@grill-me`, never `/grill-me`). `grill-me` is manual-only (`disable-model-invocation: true`): outside the model's list, no per-step cost.
    - The `mattpocock` set inside this pipeline: `tdd` tests only at the seams an approved `PLAN.md` step names, and `code-review` takes the spec from that plan (`AGENTS.md`). Do not run `setup-matt-pocock-skills`, `triage`, `to-spec` or `to-tickets` here: they add an issue-tracker process layer that competes with the `PLAN.md` ledger and the `plan`/`build`/`reviewer` agents.
    - `diagnosing-bugs` has the agent show captured artifacts (HAR files, traces, logs) and redact secrets only after they are seen (Snyk W007, high): scrub or pre-redact HAR files and production logs before a diagnosis session, and prefer env-var-based loops.
    - Cost (2026-12-29): the six model-invoked `mattpocock` descriptions are 475 tokens per step — `code-review` 132, `codebase-design` 95, `diagnosing-bugs` 68, `grilling` 64, `tdd` 60, `writing-for-agents` 56.
  ```
- verify: `rg -c -i 'third-party skills' configs/opencode/CONFIGURATION.md` → `2` (this bullet and the 3b row)
- [x] 3b In §8, after the last table row (`| **Add a rolling git-cloned skill** | …`), add:
  ```
  | **Third-party skills (`~/.agents/skills/*`)** | `npx skills check` (what is behind), then `npx skills update <names…>`; add with `npx skills add <owner/repo> -g -a opencode -y --skill <names…>`; remove with `npx skills remove <names…>`. No rebuild and no restart — OpenCode reloads skills live, the bar's SKILLS tab at its next poll (30 s). Back up the whole `~/.agents/` directory (`CLEAN-INSTALL.md` §1, §6). |
  ```
- verify: `tail -n 1 configs/opencode/CONFIGURATION.md` → the new row; the table still has one `|---|---|` line
- verify: `git -C ~/.omni-nix diff --numstat -- configs/opencode/CONFIGURATION.md` → `6` added, `0` removed
  — 2026-12-29: `2`; the new row is the last line; one `|---|---|` row; numstat `6 0`.

#### 4. `CLEAN-INSTALL.md` — back up and restore `~/.agents/`

- [x] 4a Read-only listings, so the fallback lines name what exists today:
  `npx --yes skills add JuliusBrussee/caveman --list -y` and `npx --yes skills add archify.si --list -y`.
  Keep their output out of the doc except for skill names; a lock-file name the listing no longer shows
  is left out with a note in the session, and a source the listing cannot resolve is documented as
  "from the backup only".
- [x] 4b §1 backup table: after the `| **The two repo dirs** …` row, add:
  ```
  | **Third-party skills** | the whole `~/.agents/` directory (as `agents/` on the stick) | 22 skills installed with the skills CLI (`~/.agents/skills/` + `~/.agents/.skill-lock.json`) — not in the flake: the caveman set, `archify`, `find-skills`, the `mattpocock/skills` set. One `cp -r` restores them exactly (§6 step 5); re-installing each source is the fallback. |
  ```
- [x] 4c §6 bash block: after the `omni-apply   # = sudo nixos-rebuild …` line, add step 5 (long commands
  are wrapped with `\` at about 90 columns, like the block's other lines):
  ```

  # 5. Restore the third-party skills (not in the flake). The fallback needs the
  #    first build's nodejs:
  mkdir -p ~/.agents && cp -r /run/media/usb/agents/. ~/.agents/
  ls ~/.agents/skills | wc -l    # 22 on 2026-12-29
  # Fallback without the backup — one line per source, then `npx skills check`:
  #   npx --yes skills add JuliusBrussee/caveman -g -a opencode -y --skill <the names 4a listed>
  #   npx --yes skills add vercel-labs/skills -g -a opencode -y --skill find-skills
  #   npx --yes skills add archify.si -g -a opencode -y --skill <the names 4a listed>
  #   npx --yes skills add mattpocock/skills -g -a opencode -y --skill tdd --skill code-review \
  #       --skill diagnosing-bugs --skill grilling --skill grill-me --skill writing-for-agents \
  #       --skill codebase-design
  ```
  The two `<the names 4a listed>` placeholders are replaced by what 4a printed (expected: the 12 caveman
  names in the inventory above; `archify archify-pr`).
- [x] 4d §6 verify list: after the `Claude gateway` bullet add
  `- **Skills:** `ls ~/.agents/skills | wc -l` → 22 (2026-12-29); the bar's SKILLS tab lists them with
  source `agents`.` §7 checklist: after `- [ ] Restored secrets + SSH + velocity` add
  `- [ ] Restored the third-party skills (`~/.agents/`, 22 on 2026-12-29)`.
- verify: `rg -c '\.agents' CLEAN-INSTALL.md` → the count before the step + `5` (the §1 row, the `cp` line,
  the `ls` line, the verify bullet, the checklist line)
- verify: `grep -c '<the names 4a listed>' CLEAN-INSTALL.md` → `0` (no placeholder left)
- verify: `git -C ~/.omni-nix diff --numstat -- CLEAN-INSTALL.md` → `0` removed; added = 1 (row) + the
  block's lines + 1–2 (bullet) + 1 (checklist)
- verify: the fences still pair up: `rg -c '^```' CLEAN-INSTALL.md` → an even number
  — 2026-12-29: `.agents` lines 5; no placeholder left; numstat `20 0`; 14 fences; `bash -n` on the §6 block
    OK. 4a: `archify.si` lists `archify`, `archify-pr`; `JuliusBrussee/caveman` lists 22 names today, the 15
    lock names among them — the fallback names the 12 on disk.

#### 5. Gate — stage, evaluate, build, diff

- [x] 5 Stage the four files and run `CLAUDE.md` "The check" steps 2–4:
  ```
  git -C ~/.omni-nix add configs/opencode/prompts/plan.txt configs/opencode/AGENTS.md \
      configs/opencode/CONFIGURATION.md CLEAN-INSTALL.md
  nix flake check --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1"
  mkdir -p /tmp/opencode/skills-plan && nix build --override-input velocity "git+file:///home/nikos/.config/quickshell?dirty=1" .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/skills-plan/result
  cd /tmp/opencode/skills-plan && nix path-info -r /tmp/opencode/skills-plan/result | sort > new && nix path-info -r /run/current-system | sort > old
  comm -13 old new; comm -23 old new
  ```
- verify: `nix flake check` ends with `all checks passed!`; the build exits 0.
- verify: the closure diff adds and removes only the store paths of `AGENTS.md`, `plan.txt`,
  `CONFIGURATION.md` (both deployed copies) and the Home Manager derivations that hold them; nothing from
  nixpkgs. `CLEAN-INSTALL.md` is documentation and stays out of the closure.
  — 2026-12-29: `all checks passed!` (exit 0); toplevel built (exit 0, 2 derivations); closure diff 10 added /
    10 removed, the same names: `hm_AGENTS.md`, `hm_CONFIGURATION.md`, `hm_plan.txt`, `home-manager-files`,
    `home-manager-generation`, `hm-putter.json` (the HM file manifest), the HM unit, `etc`, `system-units`, the
    toplevel — nothing from nixpkgs. The new `hm_plan.txt` is `cmp`-identical to `configs/opencode/prompts/plan.txt`.
    Re-run after the review's reword of `AGENTS.md`: `all checks passed!`, build exit 0, 10 / 10 again, same names;
    the built `hm_AGENTS.md` is `cmp`-identical to the staged copy.

#### 6. Reviewer

- [x] 6 `reviewer` subagent on `git -C ~/.omni-nix diff --cached`; apply every blocker, the should-fixes
  by judgement, and re-run the step's verify lines after any change.
- verify: the review summary is in the session; `git -C ~/.omni-nix diff --cached --numstat` still shows
  `0` removed for `plan.txt`, `AGENTS.md`, `CONFIGURATION.md`.
  — 2026-12-29: review — no blockers; one should-fix applied (the `AGENTS.md` bullet now starts with a verb,
    `Treat … as the spec`; step 2 re-verified, the gate re-run on the final tree); nit 1 verified in the velocity
    plugin (`ServiceRoot.qml:36` `pollIntervalMs: 30000`, `oc-ctl.py:73/382` `source = "agents"`, live payload
    `source=agents`); nit 2 no change (`--skill` form documented and proven by the install). Cached numstat
    `20 0` / `4 0` / `6 0` / `5 0`.

## Tests

- Structural, per step: the `verify` lines above (counts, line lengths, no removed lines, fences even).
- Evaluation and build, step 5: `nix flake check` and the toplevel build with the velocity override. The
  three `configs/opencode/` files are Home Manager file sources, so wording cannot break evaluation; the
  build proves the tree still evaluates and the closure diff shows exactly what changed.
- Live, after `omni-apply` (the user's): the deployed copies carry the new text (see After the plan).
- Not automated: the next plan written by the `plan` agent names a seam per behaviour-changing step, and
  a build that loads `tdd` does not stop to ask (A1, A2) — observed in the next sessions that use them.

## Out of scope

- The flake update (`nix flake update`), skill toggles in the bar popup, and the optional `mattpocock`
  skills (`retro`, `pr`, `improve-codebase-architecture`) — separate tasks.
- `CLAUDE.md` gets no row for `~/.agents/skills`: it documents the flake, and `CONFIGURATION.md` §7 is the
  record. `prompts/build.txt` is unchanged: the seam arrives inside the step.
- `cathrynlavery/diagram-design`: not installed; `diagrams`, `fireworks-tech-graph` and `archify` cover
  the need. Re-open only for presentation-grade or non-technical diagrams.
- Flake-managing any third-party skill (see Constraints).

## Risks / open questions

- The seam rule trades a per-test confirmation for a per-plan one. It is weaker only if plans are approved
  without reading them; the planner is told to write the seam per step, so it is on the page.
- `AGENTS.md` is global (every repo on the machine). Both statements hold wherever the Workflow section's
  plan → build → review applies; a project that does want an issue tracker says so in its own `AGENTS.md`.
- The inventory in `CONFIGURATION.md` is a dated snapshot; `~/.agents/.skill-lock.json` is the truth. The
  lock also lists `cavecrew`, `caveman-explore` and `verify-and-stop`, which have no directory on disk —
  they are left out of the fallback.
- `archify.si` is a well-known source and the form of its `skills add` line is not verified; step 4a
  settles it with a read-only listing or documents the source as backup-only.
- The names `tdd` and `code-review` in `AGENTS.md` dangle harmlessly if those skills are removed later.

## After the plan (user)

- [ ] `omni-apply`, then: `rg -c 'test seam' ~/.config/opencode/prompts/plan.txt` → `1`;
  `rg -c '^- ' ~/.config/opencode/AGENTS.md` → `17`; `rg -c -i 'third-party skills'` on
  `~/.config/opencode/CONFIGURATION.md` and `~/.opencode/CONFIGURATION.md` → `2` each.
- [ ] Next planning session: the plan carries a seam per behaviour-changing step and a build that loads
  `tdd` does not stop to ask (A1, A2 live).
- [ ] Commit this plan's files by path (the four files and `PLAN.md`); move this section to
  `docs/plan-archive.md` when done.
