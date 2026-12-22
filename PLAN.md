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

# PLAN — OpenCode → the local `llm-gateway`: provider `gateway` (`nixos-btw`)

Status: **built and gated, awaiting `omni-apply` + the commit** (2026-12-21) — provider `gateway` in the flake
module, models `smart` + `local-qwen`, reviewed with no blocking finding; A1–A7 hold, A8 is for after the switch.
The pass and the gateway's own config are the user's ("After the plan").
Date: 2026-12-21
Session scope: the user said "I am building a LLM Gateway and I need to add it to opencode without breaking existing
functionality", with a recipe from the gateway repo's chat (a `gateway` provider at `http://127.0.0.1:8090/v1`,
key `{env:GATEWAY_KEY}`). This plan covers the OpenCode side only: the gateway's own config, the pass and its model
ids are the user's and are listed under "After the plan".

## Goal

OpenCode offers the user's `llm-gateway` (local OpenAI-compatible proxy on `127.0.0.1:8090`) as provider `gateway`
with the models `smart` and `local-qwen`, authenticated from `~/.config/secrets/llm_gateway_key`; the default model,
the agents, every other provider and the local-only policy are what they are today.

## Inputs / outputs and an example

- In: the gateway's endpoint `http://127.0.0.1:8090/v1` (OpenAI format, `/v1/chat/completions`), a visitor pass
  `gw-…` minted with `llm-gateway new-key` (its hash goes under `[[keys]]` in the gateway's `config.toml`), and
  the gateway's nicknames `smart` and `local-qwen`.
- Out: `providers.gateway` in the generated `~/.config/opencode/opencode.json`; `GATEWAY_KEY` exported at bash
  startup; two documentation lines.
- Example: `opencode models` lists `gateway/local-qwen` and `gateway/smart`; picked with `/models`, `gateway/smart`
  sends `POST /v1/chat/completions` with `model: "smart"` and `Authorization: Bearer gw-…`, and the gateway picks
  the real model; `zai-gateway/glm-5.4` is still the default.

## Background (2026-12-21)

- `~/.config/opencode/opencode.json` is a read-only Home-Manager symlink, generated by `builtins.toJSON` in
  `modules/apps/opencode.nix` — the recipe's "edit `opencode.json`" cannot work. The user chose the flake module over
  the unmanaged `opencode.jsonc` (where `providers.strata` lives).
- Verified with the deployed opencode `v2.6.6` in an isolated env (`/tmp/opencode/llm-gateway/shapes.sh`: `env -i`,
  scratch HOME and XDG dirs, `opencode models --standalone`): both the recipe's legacy shape (`provider`/`npm`/
  `options` — top-level `provider` is `deprecated` in the live schema) and the repo's shape (`providers`/`package`/
  `settings`) list `gateway/local-qwen` and `gateway/smart`, exit 0, empty stderr, with `GATEWAY_KEY` unset and with
  a dummy value. The repo's shape is used.
- `gateway` is not a models.dev catalog id and no catalog provider reads `GATEWAY_KEY` (exact match against the live
  catalog; a dummy value changed no model line), so the provider and the variable enable nothing else.
- Key convention: `programs.bash.initExtra` in the module exports `ZAI_API_KEY` and `NVIDIA_NIM_API_KEY` from
  `~/.config/secrets/*`, guarded by file existence. The pass follows as `GATEWAY_KEY` from
  `~/.config/secrets/llm_gateway_key`. The name collides with nothing the gateway itself reads
  (`GATEWAY_MASTER_KEY_FILE`, `GATEWAY_ADMIN_TOKEN` per its README).
- Gateway side, read-only, not part of this plan: its `config.toml` still says `listen = "0.0.0.0:8080"` while
  Strata serves on `127.0.0.1:8080` (that config does not start; `config.example.toml` already says 8090 and Strata
  at 8080), it addresses Strata at `:8000`, both `[[keys]]` are `PASTE_HASH_HERE`, and its Strata model id
  `Qwen4-35B-A3B` is not Strata's real id `qwen4-35b-a3b-ud-q4_k_xl`. Nothing listens on 8090; the `llm-gateway` on
  19080/19081 is another session's review rig.
- Limits: context 131072 is the smallest of `smart`'s chain (Strata's); output 16384 is the local Strata
  declaration's cap in `opencode.jsonc`. A wrong limit only moves compaction; it cannot fail a request.

## Acceptance criteria

- [x] A1 The generated `opencode.json` differs from the deployed one by `providers.gateway` only:
  `jq -S 'del(.providers.gateway)'` of the new file equals `jq -S .` of the deployed one.
  — 2026-12-21: holds (steps 2 and 3); the deployed file is the live symlink target.
- [x] A2 `providers.gateway`: `package = "@opencode/ai/providers/openai-compatible"`,
  `settings.baseURL = "http://127.0.0.1:8090/v1"`, `settings.apiKey = "{env:GATEWAY_KEY}"`; models `smart` and
  `local-qwen`, each `capabilities.tools = true`, `limit.context = 131072`, `limit.output = 16384`.
  — 2026-12-21: holds; the new file's providers: `gateway nvidia-nemotron ollama opencode zai-gateway`.
- [x] A3 In the scratch env, `opencode models --standalone` on the generated file exits 0 and lists what the
  deployed file lists plus `gateway/local-qwen` and `gateway/smart` — nothing else added or removed.
  — 2026-12-21: deployed 21 model lines, generated 23, both exit 0 with empty stderr; the delta is exactly the
  two `gateway/` lines (`/tmp/opencode/llm-gateway/check-4.out`).
- [x] A4 `programs.bash.initExtra` exports `GATEWAY_KEY` from `~/.config/secrets/llm_gateway_key`, guarded by file
  existence; no pass in any tracked file.
  — 2026-12-21: `bashrc` differs by exactly the two lines of the guarded export; `gw-[A-Za-z0-9]` in the staged
  diff → `0`; the secret file does not exist yet — the user mints the pass.
- [x] A5 `CONFIGURATION.md` §2 has the `llm_gateway_key` row and §4 the `gateway` bullet; its default-model and
  agents lines are unchanged.
  — 2026-12-21: row and bullet in place; the file's staged diff has no removed line.
- [x] A6 `nix flake check` passes and the toplevel builds — evaluation only, no sudo.
  — 2026-12-21: `all checks passed!` and build exit 0, three times (after step 1, after step 3, and on the
  final staged tree after the review).
- [x] A7 The closure diff adds the new HM file tree and the generations built on top of it, removes their old
  versions, and nothing else unexplained.
  — 2026-12-21: added 10 = removed 10, the same derivation names: `bashrc`, `etc`, `hm_CONFIGURATION.md`,
  `hm_opencodeopencode.json`, `hm-putter.json`, `home-manager-files`, `home-manager-generation`, the toplevel,
  `system-units`, `unit-home-manager-nikos.service` — the two edited files and the HM / system paths that
  reference them. Nothing else.
- [ ] A8 (after `omni-apply`, user) `opencode models` lists `gateway/*`, and a prompt on `gateway/smart` is answered
  through the gateway.

## Files to touch

| File | Change |
|---|---|
| `PLAN.md` | this section |
| `modules/apps/opencode.nix` | `providers.gateway` after `providers.ollama`; the guarded `GATEWAY_KEY` export line in `programs.bash.initExtra` |
| `configs/opencode/CONFIGURATION.md` | §2 secret row; §4 provider bullet |

Not touched: `configs/opencode/local-only.opencode.json` (its policy already denies `gateway`: deny `*`, allow
`strata`, `ollama` — right, since `smart` can reach cloud providers), the agents, the default model, `CLAUDE.md`
(no provider list), the gateway repo.

## Conventions

- Nix: 2-space indent, the why next to the value, closing tags like `}; # providers.<id>`; the block follows the
  style of the `ollama` and `nvidia-nemotron` blocks and sits between them.
- `CONFIGURATION.md`: table rows and nested bullets like the neighbouring provider entries.

## Steps

#### 1. `modules/apps/opencode.nix`: the provider and the key export
- [x] Add `gateway = { … }` after `}; # providers.ollama` (the local endpoints together): the A2 block under a
  banner comment saying what the gateway is, that the model IDs are its nicknames (declared by hand — keep them in
  step with its `config.toml`), where the pass lives and how it is minted. In section 4 (`programs.bash.initExtra`)
  add the third guarded export line, `llm_gateway_key` → `GATEWAY_KEY`, and one sentence in its comment.
- verify: `git -C ~/.omni-nix add modules/apps/opencode.nix`; `nix flake check --override-input velocity
  "git+file:///home/nikos/.config/quickshell?dirty=1"` ends with `all checks passed!`; `git -C ~/.omni-nix diff
  --cached --stat` lists only that file.
  — 2026-12-21: staged only `modules/apps/opencode.nix` (+46/−1); `all checks passed!`.

#### 2. Build, closure diff and the generated config
- [x] Build the toplevel to `/tmp/opencode/llm-gateway/result`, diff the closure against `/run/current-system`,
  compare the generated `opencode.json` with the deployed one, and list the models of both in the scratch env.
- verify: A7 — anything outside the HM paths is named in the ledger, not waved through; A1 — with `HMNEW` the added
  `…-home-manager-files` path, `diff <(jq -S . "$(readlink -f ~/.config/opencode/opencode.json)") <(jq -S
  'del(.providers.gateway)' "$HMNEW/.config/opencode/opencode.json")` is empty, and `jq -r '.providers | keys[]'`
  on the new file prints `gateway nvidia-nemotron ollama opencode zai-gateway`; A4 — `git -C ~/.omni-nix diff
  --cached | grep -c 'gw-[A-Za-z0-9]'` → `0`; A3 — `/tmp/opencode/llm-gateway/check.sh` (scratch, written here)
  runs `opencode models --standalone` under `env -i` on the deployed and on the generated file: both exit 0, and
  the `diff` of the sorted lists is exactly the two `gateway/` lines added.
  — 2026-12-21: toplevel `/nix/store/cjjdks8vrzx…-nixos-system-nixos-btw-26.11.20261217.d33083e`; added 9 =
  removed 9, the same derivation names (`bashrc`, `etc`, `hm_opencodeopencode.json`, `hm-putter.json`,
  `home-manager-files`, `home-manager-generation`, the toplevel, `system-units`,
  `unit-home-manager-nikos.service`). A1: new minus `providers.gateway` == deployed, and the deployed file is the
  live symlink target. A2: providers `gateway nvidia-nemotron ollama opencode zai-gateway`, the block's fields as
  specified. A4: `bashrc` differs by exactly the two export lines; `gw-[A-Za-z0-9]` in the staged diff → `0`.
  `hm-putter.json` identical modulo the `home-manager-files` path it embeds. A3 (`/tmp/opencode/llm-gateway/
  check.sh`, last run PASS): deployed 21 model lines, generated 23, both exit 0 with empty stderr, delta =
  `gateway/local-qwen` + `gateway/smart`. One baseline oddity, not from this change: the very first run of the
  deployed file (empty scratch cache) listed 23 lines with `opencode/seaglass-alpha-free` and
  `opencode/tidepool-alpha-free`; every later run of the same file lists 21 without them — the catalog's rotating
  free models vary by fetch, not by config.

#### 3. `configs/opencode/CONFIGURATION.md`
- [x] §2: the `~/.config/secrets/llm_gateway_key` row after the `nvidia_key` one. §4: the `gateway` bullet after
  the `ollama` one — endpoint, key, nicknames, limits, no pass → no calls, local-only does not allow it.
- verify: `git -C ~/.omni-nix add configs/opencode/CONFIGURATION.md`; `nix flake check` → `all checks passed!`;
  build again to the same `result`; closure diff as in step 2; A1 and A3 still hold.
  — 2026-12-21: staged `configs/opencode/CONFIGURATION.md` (+5, no removed line — the default-model and agents
  lines are untouched); `all checks passed!`; toplevel
  `/nix/store/vydzfqzs9lby…-nixos-system-nixos-btw-26.11.20261217.d33083e`; closure diff added 10 = removed 10,
  the names of step 2 plus `hm_CONFIGURATION.md` — the doc, one store path behind both
  `~/.config/opencode/CONFIGURATION.md` and `~/.opencode/CONFIGURATION.md`, identical to the working-tree file.
  `check.sh` PASS (`/tmp/opencode/llm-gateway/check-4.out`): A1 holds; A3 deployed 21 / generated 23 model
  lines, both exit 0 with empty stderr, delta = the two `gateway/` lines.

#### 4. Review
- [x] Stage `PLAN.md`; `reviewer` subagent on `git -C ~/.omni-nix diff --cached`.
- verify: no blocking finding; anything raised is fixed and the gates re-run.
  — 2026-12-21: reviewer verdict "no blocking issues found". One MINOR: the user checklist below told the
  gateway to `listen = "0.0.0.0:8090"`, which serves the LAN — it now names `127.0.0.1:8090` as all OpenCode
  needs and the `0.0.0.0` default as a choice that exposes the proxy. Three NOTEs, all taken: the Conventions
  line's "follows" reworded; the `smart` bullet's "Z.ai and OpenRouter today" dropped (the other repo's list
  would go stale in this doc); the empty-key-file case noted on the shell check (`${GATEWAY_KEY:+set}` prints
  nothing for an empty value). One tracked file changed after the review — one line of
  `configs/opencode/CONFIGURATION.md`; no Nix changed. Gates re-run on the final staged tree: `all checks
  passed!`, build exit 0, toplevel `/nix/store/h4vdmqas6bbd…-nixos-system-nixos-btw-26.11.20261217.d33083e`,
  closure diff added 10 = removed 10 (the ten names under A7), `check.sh` PASS
  (`/tmp/opencode/llm-gateway/check-5.out`).

## Tests / verification

Evaluation only, no sudo: the five-step check in `CLAUDE.md` (stage by path → `nix flake check --override-input
velocity "git+file:///home/nikos/.config/quickshell?dirty=1"` → toplevel built to
`/tmp/opencode/llm-gateway/result` → closure diff → reviewer), plus the generated-config comparison (A1) and the
scratch `opencode models` baseline diff (A3). The wire path (Bearer header, nickname rewrite, streaming, tool
calls) needs the real gateway and a minted pass: user-side (A8).

## Out of scope

- The gateway repo: `config.toml` (listen port, Strata URL and model id, keys, routes), minting the pass, its
  dashboard, a systemd unit for it.
- The unmanaged `opencode.jsonc`, `local-only.opencode.json`, the agents and the default model, `CLAUDE.md`.
- Model discovery: whether the gateway serves `GET /v1/models` is unverified, so nothing is discovered and no
  variant is declared.

## Risks / open questions

- **The nicknames are declared by hand.** A rename in the gateway's `config.toml` makes an entry miss until this
  module follows (a rebuild).
- **Listed but unusable until the pass exists.** Without the file the export line is a no-op and the gateway
  rejects the calls; nothing else is affected.
- **The wire path is unverified** — streaming and tool calls through the proxy were never run from OpenCode.
- **`smart` can reach cloud providers** (Z.ai, OpenRouter) when the local hop fails. Fine on this machine;
  `local-only` projects must not allow `gateway`, and they already do not.
- **`GATEWAY_KEY` is exported to every process started from an interactive bash shell**, like the other two keys.
- A velocity-side failure in the gate is not from this plan.

## After the plan (user)
- [ ] Gateway side (in `~/github/ngeran/llm-gateway`, its own repo): `config.toml` → listen on port 8090 —
  `127.0.0.1:8090` is all OpenCode needs; `0.0.0.0:8090`, the `config.example.toml` default, also serves the LAN
  (a proxy that forwards to cloud providers, open behind the visitor passes alone) — your call; the Strata entries
  from `:8000` to `127.0.0.1:8080` (`config.example.toml` has them), model id `qwen4-35b-a3b-ud-q4_k_xl`;
  `./target/debug/llm-gateway new-key` and put the printed `hash = "…"` line in place of the `opencode` entry's
  `PASTE_HASH_HERE`; start the gateway (master key and admin token per its README).
- [ ] Save the pass once, mode 600, without it touching shell history:
  `(umask 077; cat > ~/.config/secrets/llm_gateway_key)`, paste it, Enter, Ctrl-D (the export line strips
  newlines). Never into a tracked file or a chat.
- [ ] `omni-apply`.
- [ ] Open a new shell (the export lives in `programs.bash.initExtra`): `echo "${GATEWAY_KEY:+set}"` → `set`
  (an empty key file exports an empty value, and an empty value prints nothing — same as the two existing key
  exports); `opencode models | grep '^gateway/'` → two lines; pick `gateway/smart` with `/models`, send a prompt,
  run a tool.
- [ ] Rollback if wanted: `sudo nixos-rebuild switch --rollback` (provider, export, docs).
- [ ] Commit this plan's files.
- [ ] Move this section to `docs/plan-archive.md` when done.
  — 2026-12-22: the first two boxes (the gateway's `config.toml`, the pass) are taken over by the plan below — its
  steps 1–2 do them and step 3 proves the wire. `omni-apply`, the new-shell check, the rollback, the commit and the
  archive stay here; A8 is read as covering `gateway-anthropic/glm-5.4` too.

---

# PLAN — OpenCode → the local `llm-gateway`, phase 2: Z.ai, Nemotron, DeepSeek V4.1 (`nixos-btw`)

Status: **built and applied** (2026-12-22; committed as `df6d22c`, `omni-apply` run by the user — the live system is
the latest build) — A7 is open until the gateway is started (nothing listens on 8090 yet); the ledger's closing
lines and the reviewer's two doc fixes are staged, uncommitted. **Rotate three secrets — see the dated note under
A2.**
Approved by the user on 2026-12-22: Q1 the environment (`api_key_env`), Q2 the
default model and the agents unchanged, Q3 DeepSeek skipped (every "Q3 only" line is out of this build), Q4 the
builder creates the two local secrets. `omni-apply` ran for phase 1 before the build (HEAD `af3b25e`, clean tree —
the revert point), so the checks compare against a live system that already has `providers.gateway`; see the dated
note under "Background".
Date: 2026-12-22
Session scope: the user asked "Opencode uses the llm-gateway to connect to Z.ai and the local llm, also explore the
possibility for opencode to use the llm gateway for DeepSeek V4.1 and Nemotron. How we can make it happen, test it
and troubleshoot in case of errors", with a guide (`~/github/ngeran/llm-gateway/how_to.md`, untracked) that walks a
throw-away gateway on `127.0.0.1:8081`. This is phase 2 of the plan above (2026-12-21: provider `gateway`, built
and gated at `b96e616`, not yet applied). Phase 2 finishes the gateway side — its live `config.toml`, the pass, the
admin token — proves the wire with curl, then extends the OpenCode side to every nickname. `omni-apply`, the
long-running gateway process and the commits stay with the user.

## Goal

OpenCode reaches the local Strata model, Z.ai (the same wire format and 1M context as today's default) and Nemotron
through the user's `llm-gateway` on `127.0.0.1:8090`, each under a nickname and with one visitor pass; the gateway's
own config is fixed and proven by curl before OpenCode is pointed at it; DeepSeek V4.1 joins the same way once a
paid key exists. The default model, the agents and the direct providers are what they are today.

## Inputs / outputs and an example

- In: the gateway's live `config.toml` (gitignored, `~/github/ngeran/llm-gateway`); Strata on `127.0.0.1:8080`
  (model `qwen4-35b-a3b-ud-q4_k_xl`); the keys bash startup already exports (`ZAI_API_KEY`, `NVIDIA_NIM_API_KEY`, and
  `GATEWAY_KEY` once phase 1 is applied); a paid DeepSeek key only for Q3.
- Out: a working `config.toml` (listen `127.0.0.1:8090`, Strata on 8080 with its real model id, env-sourced upstream
  keys, the nicknames below, the minted pass hash); two local secret files; `providers.gateway` with three more
  models and a new `providers.gateway-anthropic` in the flake; documentation with a troubleshooting table.
- Example: in OpenCode, `/models` offers `gateway/smart`; a prompt goes to
  `http://127.0.0.1:8090/v1/chat/completions` with `model: "smart"` and `Authorization: Bearer gw-…`; the gateway
  tries Strata first and, when Strata is down, Z.ai `glm-5.4`, and the answer carries the upstream's `model` field.
  `gateway-anthropic/glm-5.4` sends `POST /v1/messages` with `anthropic-beta: context-1m-2025-08-07` — the bytes
  OpenCode sends today to `api.z.ai`, only to the gateway, which adds the Z.ai key upstream.

## Background (2026-12-22, all read-only)

- Live state: `/run/current-system` predates `b96e616` (phase 1), so the deployed `opencode.json` has no `gateway`
  provider and no shell exports `GATEWAY_KEY` yet — true when this was written; `omni-apply` landed phase 1 on
  2026-12-22, before the build, so the checks below compare against a live system that already has both and the
  diffs show this plan's changes alone.
  — 2026-12-22, build session: `omni-apply` has run. The live `opencode.json` (`dfibdn0k…-home-manager-files`) has
  phase 1's `gateway` provider (`local-qwen`, `smart`); `~/.config/secrets/llm_gateway_key` did not exist yet, so
  `GATEWAY_KEY` is still empty in a new shell until step 2. Consequences for the checks: the closure diff against
  `/run/current-system` is this plan's alone, `bashrc` is unchanged, and A4 is read as "the deployed file plus the
  three Nemotron rows in `providers.gateway.models` plus `providers["gateway-anthropic"]`" — step 5's compare deletes
  exactly those. The 18080 debug instance is pid 96831 today; still left alone.
- The guide does not apply here as written: it listens on 8081 (everything else — `config.example.toml`, the gateway
  README, `opencode.nix`, phase 1 — says 8090), it edits `~/.config/opencode/opencode.json` by hand in the legacy
  V1 shape (the file is a read-only HM symlink and the repo uses V2), and it keeps its three secrets in `~/gw-test`
  (this repo keeps secrets under `~/.config/secrets/`; the pass is already wired as `llm_gateway_key`).
- The gateway's live `config.toml`: `listen = "0.0.0.0:8080"` (Strata's port — it cannot start while Strata runs),
  `strata` and `strata_anthropic` at `:8000` (Strata serves on 8080), `local-qwen` and `smart` name `Qwen4-35B-A3B`
  (Strata's real id is `qwen4-35b-a3b-ud-q4_k_xl`), `smart` has the Strata target only, `zai`/`zai_anthropic` carry
  no `api_key_env` (vault only), the `opencode` key still says `PASTE_ANOTHER_HASH_HERE`. It parses — tried on a
  copy on 18090 today: `gateway listening`, plus the expected "vault is OFF" and "dashboard … switched off" warnings.
  `target/debug/llm-gateway` (built 15:36 today) is newer than every source file and than HEAD `812618e`.
- Model ids, probed today with the exported keys (values never printed): Z.ai lists `glm-5.4`, `glm-5.3`,
  `glm-5.3-flash` on BOTH doors — `https://api.z.ai/api/coding/paas/v4/models` and
  `https://api.z.ai/api/anthropic/v1/models`. NVIDIA NIM lists the three Nemotron ids the module already pins.
  Strata's `GET /v1/models` names `qwen4-35b-a3b-ud-q4_k_xl` (131072 context).
- Doors: the gateway does no format translation, and a nickname is served through a door only when one of its
  providers speaks that door's format (`proxy.rs`, `the_model_list_only_names_what_the_door_can_serve`): plain
  `GET /v1/models` lists the OpenAI-door nicknames, a request with `anthropic-version` the Anthropic-door ones. So
  Z.ai gets two sets of nicknames — the OpenAI door inside the `smart` chain (Strata speaks OpenAI format only) and
  the Anthropic door for glm-5.4 itself, where the gateway passes every `anthropic-*` header through and adds the
  Z.ai key: the 1M-context beta works unchanged. Through the OpenAI door glm-5.4 has no verified 1M opt-in, which is
  why there is no `gateway/glm-5.4`.
- Upstream keys: `api_key_env` is read from the gateway's own environment at startup (vault first, then env). A
  gateway started from an interactive bash inherits `ZAI_API_KEY` / `NVIDIA_NIM_API_KEY` (pid 58803's environ shows
  exactly that) — one source of truth, no master key, no dashboard entry. A provider with no key anywhere is still
  called, without a header, and a 401/403 then logs `provider 'x' answered 401 Unauthorized and the gateway has no
  key for it (env var … is not set …)`.
- DeepSeek V4.1: the free Zen model `deepseek-v4.1-flash-free` cannot go through the gateway — an anonymous call to
  `https://opencode.ai/zen/v1/chat/completions` answers `429 Free usage limit reached. Free models work in OpenCode`,
  and the gateway forwards none of the client headers that would identify OpenCode. It stays on the direct
  `opencode` provider. A paid key does go through: DeepSeek's official API is OpenAI-compatible at
  `https://api.deepseek.com/v1`, model `deepseek-flash` — the id the official pricing page lists today for the
  current V4.1 Flash (`deepseek-v4-pro`, `deepseek-v4-flash` beside it). `DEEPSEEK_API_KEY` is not a catalog
  variable on this install (a scratch value changed no `opencode models` line), so it enables nothing else. No
  DeepSeek key exists on the machine, and none of its limits are published on that page — the row below is
  conservative.
- OpenCode V2 provider schema (Context7, `packages/schema/src/config/provider.ts`): `package`, `name`, `settings`
  (`baseURL`, `apiKey`), top-level `headers`, `models` — the shape the module uses; `@opencode/ai/providers/anthropic`
  is what `zai-gateway` uses. `OPENCODE_CONFIG` points the CLI at another config file and `opencode run
  --standalone -m provider/model` runs one prompt; the phase-1 scratch harness (`/tmp/opencode/llm-gateway/check.sh`,
  `env -i`, scratch XDG dirs) is the model for both.
- Ports today: 8080 Strata (pid 13523, `--parallel 1`); a debug gateway from another session listens on
  `127.0.0.1:18080` (`/tmp/gw-local/config.toml`, pid 58803) and is left alone; nothing on 8090.

## The nicknames (one table, both sides)

| Nickname (= OpenCode model id) | Door | Gateway provider → upstream model | OpenCode limits (context / output) |
|---|---|---|---|
| `local-qwen` | OpenAI | `strata` → `qwen4-35b-a3b-ud-q4_k_xl` | 131072 / 16384 (unchanged) |
| `smart` | OpenAI | `strata` → `qwen4-35b-a3b-ud-q4_k_xl`, then `zai` → `glm-5.4` | 131072 / 16384 (unchanged) |
| `nemotron-3.5-lightning` | OpenAI | `nvidia` → `nvidia/nemotron-3.5-lightning-30b-a3b` | 262144 / 32768 |
| `nemotron-3.5-super-vl` | OpenAI | `nvidia` → `nvidia/nemotron-3.5-super-vl-120b-a12b` | 1048576 / 8192 |
| `nemotron-3-ultra` | OpenAI | `nvidia` → `nvidia/nemotron-3-ultra-550b-a55b` | 1000000 / 32768 |
| `deepseek-v4.1-flash` (Q3 only) | OpenAI | `deepseek` → `deepseek-flash` | 131072 / 8192 (conservative) |
| `glm-5.4` | Anthropic | `zai_anthropic` → `glm-5.4` | 1000000 / 131072 |
| `glm-5.3-flash` | Anthropic | `zai_anthropic` → `glm-5.3-flash` | 1000000 / 65536 |

The OpenAI-door rows are `gateway/<nickname>`; the Anthropic-door rows `gateway-anthropic/<nickname>`. Every limit
except DeepSeek's is the direct provider's number — same wire.

## Acceptance criteria

- [x] A1 The gateway's live `config.toml` starts on `127.0.0.1:8090` with the real Strata id, Strata on 8080, the
  nicknames of the table, `smart` = Strata then Z.ai `glm-5.4`, and `api_key_env` on `zai`, `zai_anthropic`, `nvidia`
  (and `deepseek` with Q3). Its startup log has no `env var ZAI_API_KEY is not set` / `NVIDIA_NIM_API_KEY is not set`
  line.
- [x] A2 The pass and the admin token exist under `~/.config/secrets/`, mode 600, and appear in neither the ledger, a
  commit nor a chat; only the pass hash is in `config.toml`.
  — 2026-12-22: held through the build — step 2's minting printed nothing, and the pass-shaped grep on every
  staged diff gave `0`.
  — 2026-12-22, after `omni-apply`: **the builder broke this.** A post-apply check script
  (`/tmp/opencode/gw-plan/live-check.sh`, rewritten since) printed the values of `GATEWAY_KEY`, `ZAI_API_KEY` and
  `NVIDIA_NIM_API_KEY` into the session's output — a wrong parameter expansion (`${VAR:-unset}` gives the value
  when the variable is set). No tracked file and no file under `/tmp` holds them; they are in this session's
  transcript (stored locally, and sent to the model provider as context). A leaked key is rotated, not only
  deleted: new Z.ai and NVIDIA keys from their consoles into `~/.config/secrets/zai_key` and `nvidia_key`; a new
  pass with `./target/debug/llm-gateway new-key` — its `hash = "…"` into `config.toml`'s `opencode` key, the pass
  into `~/.config/secrets/llm_gateway_key`; then a new shell and a gateway restart (it reads its keys at start).
- [x] A3 Wire: against a temporary instance, `GET /v1/models` lists exactly the OpenAI-door rows and — with
  `anthropic-version` — the Anthropic-door ones; every new nickname answers a one-line prompt with the upstream's
  `model` name; a streamed answer and a tool call cross both doors intact; `smart` is answered by `glm-5.4` when its
  Strata target is unreachable; `/admin/providers` reports `zai` as `env`.
- [x] A4 The generated `opencode.json` differs from the deployed one by `providers.gateway` (phase 1's block plus the
  Nemotron rows, plus DeepSeek with Q3) and by `providers["gateway-anthropic"]` only.
  — 2026-12-22: passed — `jq -S .` of the deployed file equals `jq -S 'del(<the three Nemotron rows>,
  .providers["gateway-anthropic"])'` of the generated one, before and after step 6; phase 1's block was already
  applied, so the delta is this plan's rows alone.
- [x] A5 Gate 1–5: `all checks passed!`, toplevel built to `/tmp/opencode/gw-plan/result`, closure diff = the HM paths
  only, reviewer without a blocking finding; no key-shaped string in the staged diff.
  — 2026-12-22: passed — `all checks passed!` at steps 4, 6 and 7; toplevel at `/tmp/opencode/gw-plan/result`
  (`vvhkhb2yrqm…`, after the last doc edit); closure diff 9 added / 9 removed, the same derivation names —
  generation paths only (`etc`, `hm-putter.json`, `hm_CONFIGURATION.md`, `hm_opencodeopencode.json`,
  `home-manager-files`, `home-manager-generation`, the toplevel, `system-units`,
  `unit-home-manager-nikos.service`); the reviewer found nothing blocking; the pass-shaped grep on the staged
  diff gives `0`.
- [x] A6 `CONFIGURATION.md` names the new secret files, both providers, the nickname table and the troubleshooting
  rows.
  — 2026-12-22: passed — §2 rows `llm_gateway_key` and `llm_gateway_admin_token`; §4 bullets `gateway` and
  `gateway-anthropic` carrying every nickname of the table with its limits, and the gateway table with step 3's
  exact wordings.
- [ ] A7 (after `omni-apply`, user) phase 1's A8 plus `gateway-anthropic/glm-5.4`: listed, a prompt answered, a tool
  run.
  — 2026-12-22, after `omni-apply` (live = the latest build, `vvhkhb2yrqm…`): listed — `opencode models` prints all
  seven rows; `GATEWAY_KEY` is set in a new interactive bash. The prompt and the tool wait for the gateway to be
  started: nothing listens on 8090.

## Files to touch

| File | Change |
|---|---|
| `~/github/ngeran/llm-gateway/config.toml` | gitignored live config: listen, the two Strata URLs, the Strata model ids, `smart`'s second target, `api_key_env`, provider `nvidia` (+ `deepseek` with Q3), the new nicknames, the `opencode` key's hash. Copied first to `/tmp/opencode/gw-plan/config.toml.orig` — it is untracked, so that copy is the only revert point |
| `~/.config/secrets/llm_gateway_key`, `~/.config/secrets/llm_gateway_admin_token` | new, mode 600 (step 2, Q4) |
| `~/.config/secrets/deepseek_key` | new, the user's, with Q3 only |
| `modules/apps/opencode.nix` | three models in `providers.gateway.models`; `providers.gateway-anthropic` after it; the `DEEPSEEK_API_KEY` export line with Q3 |
| `configs/opencode/CONFIGURATION.md` | §2 secret rows; §4 the `gateway` bullet rewritten, a `gateway-anthropic` bullet, a troubleshooting table |
| `PLAN.md` | this section; the dated note under phase 1's user checklist |

Not touched: any tracked file of the gateway repo (`config.example.toml`, `README.md`, `CLIENTS.md` — the last one's
OpenCode example is still the legacy V1 shape), the agents, the default model, the direct providers,
`local-only.opencode.json` (still right to deny `gateway`: `smart` reaches the cloud, and `gateway-anthropic` is
cloud only — the same `*` rule denies it), `CLAUDE.md`.

## Conventions

- Nix as in phase 1: 2-space indent, the why next to the value, closing tags `}; # providers.<id>`. The new block
  copies `zai-gateway` (package, `settings`, `headers`, `models`) and sits right after `providers.gateway`.
- `{env:VAR}` only; never a literal key in a tracked file. Secret files only under `~/.config/secrets/`, mode 600.
- The gateway's rules hold: no format translation, one door per nickname, the visitor pass never goes upstream, only
  `body["model"]` is rewritten. Its config is TOML with `deny_unknown_fields` — a typo is refused at startup by name.
- Scratch under `/tmp/opencode/gw-plan/`. The temporary gateway instances are the builder's to start AND stop, by
  pid — never `pkill -x llm-gateway`, which would also take the 18080 instance.
- `omni-apply`, the long-running gateway, the commits: the user's.

## Steps

#### 0. Revert point and the binary
- [x] `mkdir -p /tmp/opencode/gw-plan && cp ~/github/ngeran/llm-gateway/config.toml
  /tmp/opencode/gw-plan/config.toml.orig`; in the gateway repo `nix shell nixpkgs#cargo nixpkgs#gcc --command cargo
  build --locked` (a rebuild — no source changes in this plan).
- verify: `cmp` of the live file and the copy is silent; build exit 0; `ss -ltn | grep -c ':8090 '` → `0`;
  `echo "${ZAI_API_KEY:+set} ${NVIDIA_NIM_API_KEY:+set}"` → `set set` in the builder's shell (the temporary
  instances inherit them).
  — 2026-12-22: passed — copy identical (`cmp` silent); `cargo build --locked` finished in 0.07 s (exit 0, binary
  unchanged, 15:36:52); nothing on 8090; both keys set in the builder's shell.

#### 1. The gateway's live `config.toml`
- [x] Edit, in this order:
  - `listen = "127.0.0.1:8090"` (was `0.0.0.0:8080`: Strata's port, and the LAN).
  - `[providers.strata] base_url = "http://127.0.0.1:8080/v1"` and `[providers.strata_anthropic] base_url =
    "http://127.0.0.1:8080"` (both were `:8000`).
  - `api_key_env = "ZAI_API_KEY"` added to `[providers.zai]` and `[providers.zai_anthropic]`.
  - New providers, next to the others:
    ```toml
    [providers.nvidia]
    base_url = "https://integrate.api.nvidia.com/v1"
    api_key_env = "NVIDIA_NIM_API_KEY"

    [providers.deepseek]            # Q3 only
    base_url = "https://api.deepseek.com/v1"
    api_key_env = "DEEPSEEK_API_KEY"
    ```
  - `[[models.local-qwen]]` and the Strata target of `[[models.smart]]`: `model = "qwen4-35b-a3b-ud-q4_k_xl"` (was
    `Qwen4-35B-A3B`).
  - New targets, per the table:
    ```toml
    [[models.smart]]
    provider = "zai"
    model = "glm-5.4"

    [[models.glm-5.4]]
    provider = "zai_anthropic"
    model = "glm-5.4"

    [[models.glm-5.3-flash]]
    provider = "zai_anthropic"
    model = "glm-5.3-flash"

    [[models.nemotron-3.5-lightning]]
    provider = "nvidia"
    model = "nvidia/nemotron-3.5-lightning-30b-a3b"

    [[models.nemotron-3.5-super-vl]]
    provider = "nvidia"
    model = "nvidia/nemotron-3.5-super-vl-120b-a12b"

    [[models.nemotron-3-ultra]]
    provider = "nvidia"
    model = "nvidia/nemotron-3-ultra-550b-a55b"

    [[models.deepseek-v4.1-flash]]  # Q3 only
    provider = "deepseek"
    model = "deepseek-flash"
    ```
  - Everything else — the `zai` → glm-5.3 and OpenRouter nicknames, the `claude-*` aliases, the `claude-code` key,
    `[dashboard]` — stays as it is.
- verify: step 3's temporary start prints `gateway listening on 127.0.0.1:8090` and no `… is not set` line for the
  two keys (A1); both `GET /v1/models` lists match the table (A3).
  — 2026-12-22: edited, with two corrections to this plan on the way. (1) A nickname with dots must be quoted in
  TOML: `[[models.nemotron-3.5-lightning]]` is read as nested keys and refused at startup (`error: bad config:
  TOML parse error at line 87 … invalid type: map, expected a sequence`); now `[[models."nemotron-3.5-lightning"]]`,
  `"nemotron-3.5-super-vl"`, `"glm-5.4"`, `"glm-5.3-flash"`. (2) The live file already gave `smart` three targets
  (Strata, `zai` → `glm-5.3`, OpenRouter Claude) — the Background above was wrong on that point; the new
  `zai` → `glm-5.4` target went in as the second hop, the older two stay after it. Left as found: `claude-local-gw`
  still names `Qwen4-35B-A3B` (a `claude-*` alias, out of scope). Verified by step 3.

#### 2. The pass and the admin token (Q4)
- [x] In the gateway repo — neither value is echoed:
  ```bash
  OUT=$(./target/debug/llm-gateway new-key)
  KEY=$(printf '%s\n' "$OUT" | grep -o 'gw-[0-9a-f]\{64\}'); HASH=$(printf '%s\n' "$OUT" | sed -n 's/^ *hash = "\(.*\)"$/\1/p')
  (umask 077; printf '%s' "$KEY" > ~/.config/secrets/llm_gateway_key)
  (umask 077; head -c 24 /dev/urandom | base64 > ~/.config/secrets/llm_gateway_admin_token)
  ```
  then `HASH` replaces `PASTE_ANOTHER_HASH_HERE` in the `opencode` key. The hand-made alternative (Q4): the token with
  the same `head -c 24 … | base64` line, the pass with `(umask 077; cat > ~/.config/secrets/llm_gateway_key)`, paste,
  Enter, Ctrl-D — the pass then has to be minted by hand and its hash pasted.
- verify: `stat -c '%a %s %n'` on both files → `600`, the pass 67 bytes (`gw-` + 64 hex, no newline);
  `grep -c 'PASTE_ANOTHER' ~/github/ngeran/llm-gateway/config.toml` → `0`; `git -C ~/github/ngeran/llm-gateway
  status --porcelain` names neither `config.toml` (ignored) nor a new file; `git -C ~/.omni-nix diff --cached | grep -c
  'gw-[A-Za-z0-9]'` → `0` (re-checked at step 7).
  — 2026-12-22: passed (`mint.sh`) — pass 67 bytes, admin token 33 bytes (32 + newline; `$(cat …)` strips it), both
  mode 600, neither printed; placeholders left 0; the gateway repo's status names neither `config.toml` nor a new
  file; 0 key-shaped strings in the omni-nix staged diff.

#### 3. Wire tests against a temporary instance
- [x] Start one from the builder's shell, test, stop it by pid:
  ```bash
  cd ~/github/ngeran/llm-gateway
  GATEWAY_ADMIN_TOKEN="$(cat ~/.config/secrets/llm_gateway_admin_token)" ./target/debug/llm-gateway config.toml \
    > /tmp/opencode/gw-plan/gateway-8090.log 2>&1 & GW_PID=$!
  KEY=$(cat ~/.config/secrets/llm_gateway_key); TOKEN=$(cat ~/.config/secrets/llm_gateway_admin_token); GW=http://127.0.0.1:8090
  curl -s $GW/healthz
  curl -s -H "Authorization: Bearer $KEY" $GW/v1/models | jq -r '.data[].id' | sort                              # OpenAI-door rows
  curl -s -H "x-api-key: $KEY" -H "anthropic-version: 2023-06-01" $GW/v1/models | jq -r '.data[].id' | sort       # Anthropic-door rows
  for m in local-qwen smart nemotron-3.5-lightning nemotron-3.5-super-vl nemotron-3-ultra deepseek-v4.1-flash; do
    curl -s $GW/v1/chat/completions -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
      -d "{\"model\":\"$m\",\"messages\":[{\"role\":\"user\",\"content\":\"Reply with exactly: ok\"}],\"max_tokens\":512}" \
      | jq -c --arg m "$m" '{asked: $m, model, text: .choices[0].message.content, error}'
  done
  for m in glm-5.4 glm-5.3-flash; do
    curl -s $GW/v1/messages -H "x-api-key: $KEY" -H "anthropic-version: 2023-06-01" -H "Content-Type: application/json" \
      -d "{\"model\":\"$m\",\"max_tokens\":64,\"messages\":[{\"role\":\"user\",\"content\":\"Reply with exactly: ok\"}]}" \
      | jq -c --arg m "$m" '{asked: $m, model, text: [.content[]? | .text?], error}'
  done
  curl -sN $GW/v1/chat/completions -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d '{"model":"local-qwen","stream":true,"messages":[{"role":"user","content":"Count from 1 to 5"}],"max_tokens":48}' | grep -c '^data:'
  curl -s $GW/v1/chat/completions -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d '{"model":"local-qwen","messages":[{"role":"user","content":"What is the weather in Paris? Use the tool."}],"tools":[{"type":"function","function":{"name":"get_weather","description":"Current weather for a city","parameters":{"type":"object","properties":{"city":{"type":"string"}},"required":["city"]}}}],"max_tokens":512}' \
    | jq -c '[.choices[0].message.tool_calls[]? | .function.name]'
  curl -s $GW/v1/messages -H "x-api-key: $KEY" -H "anthropic-version: 2023-06-01" -H "Content-Type: application/json" \
    -d '{"model":"glm-5.4","max_tokens":512,"tools":[{"name":"get_weather","description":"Current weather for a city","input_schema":{"type":"object","properties":{"city":{"type":"string"}},"required":["city"]}}],"messages":[{"role":"user","content":"What is the weather in Paris? Use the tool."}]}' \
    | jq -c '[.content[].type]'
  curl -s -H "Authorization: Bearer $TOKEN" $GW/admin/providers | grep -o '"source":"[a-z]*"' | sort | uniq -c
  curl -s -o /dev/null -w '%{http_code}\n' $GW/dashboard
  curl -s $GW/v1/chat/completions -H "Authorization: Bearer $KEY" -H "Content-Type: application/json" \
    -d '{"model":"glm-5.4","messages":[{"role":"user","content":"ok"}],"max_tokens":16}'      # wrong door, on purpose
  curl -s $GW/v1/chat/completions -H "Content-Type: application/json" \
    -d '{"model":"smart","messages":[{"role":"user","content":"ok"}],"max_tokens":16}'        # no pass, on purpose
  kill -INT $GW_PID; wait $GW_PID
  ```
  Expected: every prompt row carries `model` = the upstream's name and a non-empty `text` (a reasoning model may
  spend part of `max_tokens` thinking — 512 leaves room); the stream has several `data:` lines; both tool probes
  name `get_weather` / contain `tool_use` (a model that answers in prose instead is recorded, not a blocker — the
  point is that `tools` and the `tool_calls` / `tool_use` blocks cross the gateway unchanged); `/admin/providers`
  says `"source":"env"` for `zai` and `nvidia`; `/dashboard` is `200`; the two deliberate mistakes give the
  door-mismatch and the `missing API key` error — their exact wording goes into the table of step 6. `deepseek-v4.1-flash`
  is in the loop only with Q3 and a key file.
  Then the fallback: a second scratch instance, started from `/tmp/opencode/gw-plan`, on `18090`, with a copy of the
  file whose `listen` is `127.0.0.1:18090` and whose `strata` base_url is `http://127.0.0.1:18099/v1` (nothing
  listens there); `smart` must be answered by `glm-5.4`. Stop it the same way.
- verify: A3 holds; `ss -ltn | grep -cE ':(8090|18090) '` → `0`; each log ends with the shutdown line; outputs kept
  under `/tmp/opencode/gw-plan/`.
  — 2026-12-22: PASS (`wire.sh`, output `wire.out`). Startup: no "is not set" line for `ZAI_API_KEY` /
  `NVIDIA_NIM_API_KEY`, listening on 127.0.0.1:8090. `GET /v1/models`: OpenAI door = `local-qwen`,
  `nemotron-3.5-lightning`, `nemotron-3.5-super-vl`, `nemotron-3-ultra`, `smart`; Anthropic door =
  `claude-haiku-gw`, `claude-local-gw`, `claude-sonnet-gw`, `glm-5.3-flash`, `glm-5.4`. One prompt each:
  `local-qwen` and `smart` → `qwen4-35b-a3b-ud-q4_k_xl`; `nemotron-3.5-lightning` →
  `nvidia/nemotron-3.5-lightning-30b-a3b`; `nemotron-3.5-super-vl` → answered "ok", the upstream reports its
  model as `private/nvidia/nemotron-3.5-super-120b-a12b`; `nemotron-3-ultra` → `nvidia/nemotron-3-ultra-550b-a55b`;
  `glm-5.4` and `glm-5.3-flash` → their own names (Z.ai's Anthropic door takes the gateway's default Bearer
  auth). Stream: 31 `data:` lines, ends with `[DONE]`. Tools: OpenAI door → `tool_calls` `get_weather`
  `{"city":"Paris"}`; Anthropic door → one `tool_use` block, `stop_reason` `tool_use`. `/admin/providers`: `zai`,
  `zai_anthropic`, `nvidia` = `env`; the Strata and OpenRouter providers = `none`. `/dashboard` 200. Deliberate
  mistakes: wrong admin token → 401 `{"error":{"message":"wrong admin token","type":"gateway_error"}}`;
  `glm-5.4` on `/v1/chat/completions` → 400 `model 'glm-5.4' has no provider that speaks the openai format`; no
  pass → 401 `missing API key (Authorization: Bearer ... or x-api-key)`. Fallback (scratch copy on 18090, Strata →
  `127.0.0.1:18099`): `smart` answered by `glm-5.4`, log `WARN … strata unreachable: error sending request (for
  url http://127.0.0.1:18099/v1/chat/completions), trying next target`. Both instances stopped by pid (exit 0,
  shutdown line); nothing left on 8090/18090; the 18080 instance untouched.

#### 4. `modules/apps/opencode.nix`
- [x] In `providers.gateway.models`, after `smart`: the three Nemotron rows (and `deepseek-v4.1-flash` with Q3), each
  `capabilities.tools = true` with the table's limits and a name ending in "(via llm-gateway)"; one sentence more in
  the banner comment: the list is the gateway's `config.toml`, OpenAI door only. After `}; # providers.gateway` a new
  `gateway-anthropic` block copied from `zai-gateway`: `package = "@opencode/ai/providers/anthropic"`, `name =
  "llm-gateway (local, Anthropic door)"`, `settings.baseURL = "http://127.0.0.1:8090/v1"`, `settings.apiKey =
  "{env:GATEWAY_KEY}"`, `headers = { anthropic-beta = "context-1m-2025-08-07"; }` (no `authorization` header: the
  gateway reads the pass from `x-api-key` and never forwards it), models `glm-5.4` and `glm-5.3-flash` with the direct
  provider's limits. With Q3: a fourth guarded export line in `programs.bash.initExtra`, `~/.config/secrets/deepseek_key`
  → `DEEPSEEK_API_KEY`, and one sentence in its comment.
- verify: `git -C ~/.omni-nix add modules/apps/opencode.nix`; `nix flake check --override-input velocity
  "git+file:///home/nikos/.config/quickshell?dirty=1"` ends with `all checks passed!`; `git -C ~/.omni-nix diff
  --cached --stat` lists only that file.
  — 2026-12-22: passed — `modules/apps/opencode.nix` staged (64 insertions, 1 deletion; `git diff --cached --stat`
  names only it): the three Nemotron rows after `smart`, the banner sentence, the `gateway-anthropic` block after
  `}; # providers.gateway` (no `authorization` header); `nix flake check …` → `all checks passed!`. Q3 skipped → no
  DeepSeek row and no fourth export line.

#### 5. Build, closure diff, the generated config, the scratch model lists
- [x] Build the toplevel to `/tmp/opencode/gw-plan/result`; closure diff against `/run/current-system` (phase 1 is
  not applied, so the diff is both phases: the names of phase 1's step 3, plus `hm_CONFIGURATION.md` after step 6);
  compare the generated `opencode.json` with the deployed one; list the models of both files in the scratch env
  (a `check.sh` under `/tmp/opencode/gw-plan/`, adapted from the phase-1 one: `del(.providers.gateway,
  .providers["gateway-anthropic"])`, the expected delta = the table's rows as `gateway/…` and `gateway-anthropic/…`
  lines). Then, with the 8090 instance of step 3 up again, one prompt through OpenCode itself in that scratch env
  (`GATEWAY_KEY` from the file; the live `prompts/`, `agents/`, `commands/` copied in):
  `opencode run --standalone -m gateway/smart "Reply with exactly: ok"`, and the same on
  `gateway-anthropic/glm-5.4`; stop the instance after.
- verify: A4 — `diff` of `jq -S .` on the deployed file against `jq -S 'del(.providers.gateway,
  .providers["gateway-anthropic"])'` on the new one is empty; `jq -r '.providers | keys[]'` prints `gateway
  gateway-anthropic nvidia-nemotron ollama opencode zai-gateway`; the model keys of both providers are the table's;
  `bashrc` differs from the live one by the `GATEWAY_KEY` line (and `DEEPSEEK_API_KEY` with Q3) — phase 1's line,
  applied together with this plan (written before phase 1 was applied; since then `bashrc` is byte-identical — see
  the result line below); `hm-putter.json` identical modulo the HM path. The scratch `opencode models` delta
  is exactly the added lines, nothing removed (the catalog's rotating `opencode/*-free` lines vary by fetch — phase
  1's note — so the deployed file is listed twice and the stable list is used). A5 — anything outside the HM paths is
  named in the ledger, not waved through. The two `opencode run` probes answer — or, if the scratch env cannot load
  the plugin or the `{file:…}` references, the message is recorded and A7 covers OpenCode-level runs after
  `omni-apply`.
  — 2026-12-22: passed — result `fhrmy2x1…-nixos-system-nixos-btw-26.11.20261217.d33083e`; closure diff 8 added / 8
  removed, the same derivation names (`etc`, `hm-putter.json`, `hm_opencodeopencode.json`, `home-manager-files`,
  `home-manager-generation`, the toplevel, `system-units`, `unit-home-manager-nikos.service`) — HM paths only; A4
  identical, both providers carry the table's fields and limits; `bashrc` byte-identical to the live one (the user
  applied phase 1 before this build, so the `GATEWAY_KEY` line is already there — the diff is this plan's alone);
  `hm-putter.json` identical modulo the HM path; scratch `opencode models --standalone` 23 → 28 lines, the delta
  exactly the five new ones (`check.sh` → PASS; its first run's two FAILs were harness bugs, fixed: jq `keys` sorts
  `-` before `.`, and a `cp` of the 444 store file made a 444 copy that the next `cp` could not overwrite). Probes
  on a temporary 8090 instance: `opencode run --standalone -m gateway/smart "Reply with exactly: ok"` → `ok` (log
  `finished key=opencode model=smart provider=strata … status=200 streamed=true fallbacks=0`), the same on
  `gateway-anthropic/glm-5.4` → `ok` (`provider=zai_anthropic … status=200 streamed=true`); instance stopped by pid.
  Seen in that log only: a second `finished` line per request with `error=Some("connection closed before the answer
  finished")` — OpenCode closes the stream itself once it has the answer (a row in §4's table; the gateway repo is
  untouched).

#### 6. `configs/opencode/CONFIGURATION.md`
- [x] §2: a row for `llm_gateway_admin_token` (and `deepseek_key` with Q3) after the `llm_gateway_key` one. §4: the
  `gateway` bullet rewritten — OpenAI door, the nicknames, the limits, the wire status after step 3 — and a
  `gateway-anthropic` bullet after it; a short "gateway: what you see → what it means" table at the end of §4 with
  the exact messages recorded in step 3.
- verify: `git -C ~/.omni-nix add configs/opencode/CONFIGURATION.md`; `nix flake check` → `all checks passed!`; build
  again to the same `result`; closure diff as in step 5 plus `hm_CONFIGURATION.md`; A4 and the scratch delta still
  hold.
  — 2026-12-22: passed — §2: the `llm_gateway_key` row names both providers now, a `llm_gateway_admin_token` row
  follows it; §4: the `gateway` bullet rewritten (OpenAI door, start command, nicknames with limits, TOML quoting,
  wire status), a `gateway-anthropic` bullet after it, and the "what you see → what it means" table at the end of §4
  (step 3's wordings plus the double `finished` line seen at step 5). `nix flake check` → `all checks passed!`;
  rebuilt to `c4wqk1sz…`; closure diff 9 added / 9 removed — step 5's names plus `hm_CONFIGURATION.md`; A4 identical
  and the scratch delta exactly the five lines (`check.sh` → PASS). One harness correction on the way: the pass
  grep was `gw-[A-Za-z0-9]`, which also hits `gw-plan` (this plan's own scratch paths) — it is `gw-[0-9a-f]{8,}`
  from here on, the real pass shape.

#### 7. Review
- [x] Stage `PLAN.md`; `reviewer` subagent on `git -C ~/.omni-nix diff --cached`.
- verify: no blocking finding; anything raised is fixed and the gates re-run.
  — 2026-12-22: passed — the reviewer (read-only) on the staged diff found no blocking finding; its three
  non-blocking notes are fixed (the docs table's intro says which wordings were recorded and which are the gateway
  source's own strings; the `nemotron-3.5-super-vl` row notes NVIDIA's own name for the model; this file's two
  pre-build sentences now say phase 1 was applied) and gate 1–4 ran again after the doc edit: `all checks passed!`,
  toplevel rebuilt, `check.sh` → PASS. Pass-shaped grep `gw-[0-9a-f]{8,}` on the staged diff → `0`.

## Tests / verification

Evaluation only, no sudo: the five-step check in `CLAUDE.md` (stage by path → `nix flake check --override-input
velocity "git+file:///home/nikos/.config/quickshell?dirty=1"` → toplevel built to `/tmp/opencode/gw-plan/result` →
closure diff → reviewer), the generated-config comparison (A4) and the scratch `opencode models` / `opencode run`
probes (step 5). The gateway side is proven by curl against temporary instances (A3) before OpenCode is touched.
Nothing is switched and no gateway is left running; `omni-apply` and the long-running gateway are the user's.

## Troubleshooting (goes into `CONFIGURATION.md` §4 with the exact wordings of step 3)

| You see | It means | Do this |
|---|---|---|
| `cannot listen on 127.0.0.1:8090: Address already in use …` at startup | another gateway holds the port | `ss -ltnp \| grep ':8090 '`, stop that pid, start again |
| a startup error that names a field (`unknown field …`, a duplicate, `… is not an ip:port`) | a typo in `config.toml` — every table refuses unknown keys | fix the named field; `diff /tmp/opencode/gw-plan/config.toml.orig ~/github/ngeran/llm-gateway/config.toml` |
| `cannot listen on 0.0.0.0:8080` in the log | the old `listen` line is back | step 1 |
| `INFO provider 'zai': env var ZAI_API_KEY is not set (a vault key can be used instead)` at startup | the gateway was started from a shell that does not export the key | start it from a new interactive bash; `echo "${ZAI_API_KEY:+set}"` must print `set` there first |
| `WARN GATEWAY_ADMIN_TOKEN is not set: the dashboard and key onboarding are switched off` | started without the token | prefix the start command with `GATEWAY_ADMIN_TOKEN="$(cat ~/.config/secrets/llm_gateway_admin_token)"`; the models work without it |
| `WARN no GATEWAY_MASTER_KEY: the key vault is OFF` | expected with the env route (Q1) | nothing |
| `WARN key 'opencode' may use every model (its allow-list has "*")` | the pass may ask for any nickname | nothing, or list the nicknames in that key's `models` |
| `missing API key` / `invalid key` error body | no `Authorization: Bearer gw-…`, or a pass whose hash is not under `[[keys]]` | the pass file against the `hash` line (step 2); in OpenCode `GATEWAY_KEY` stays empty until `omni-apply` and a new shell |
| a nickname refused on one of the doors | asked through the wrong door (`glm-5.4` on `/v1/chat/completions`, `smart` on `/v1/messages`) | the table: `gateway` is the OpenAI door, `gateway-anthropic` the Anthropic door |
| `502 … all providers failed: strata …`, connection refused in the log | Strata is down, or its `base_url` still says `:8000` | `curl 127.0.0.1:8080/v1/models`; step 1 |
| `502 … all providers failed: zai …`, and the log's `answered 401 … has no key for it` | no Z.ai key in the gateway's environment | the `api_key_env` rows of step 1; restart from a shell that exports it |
| an upstream `400` / `Unknown Model` passed through | a nickname maps to an id the provider does not know | the id in the table; `GET <upstream>/models` |
| `429` with `Retry-After` | the LAST target's rate limit, passed through | wait; a chain moves on only after a connect error, a 5xx, a 429, a 408 or 600 s without a first byte |
| DeepSeek `401` (with the no-key hint) / `402` | no key / empty balance | `~/.config/secrets/deepseek_key` (Q3), top up, restart the gateway |
| `opencode models` shows no `gateway/` line | the config is not applied | `omni-apply` (brings phase 1 too); `readlink -f ~/.config/opencode/opencode.json` is the new store path |
| `gateway/*` is listed, every call says connection refused | the gateway is not running | start it ("After the plan"); the direct providers keep working meanwhile |
| dashboard `admin is off` / `wrong admin token` / `too many wrong admin tokens` | no token set / another word / five wrong guesses, shut until the minute is over | the start command; `cat ~/.config/secrets/llm_gateway_admin_token`; wait a minute |

## Out of scope

- A systemd unit for the gateway (and for Strata), a release build, `admin_listen`, the vault / master-key route.
- Any tracked file of the gateway repo, including `CLIENTS.md`'s legacy OpenCode example and `config.example.toml`.
- The free Zen DeepSeek through the gateway (refused for other clients — verified today);
  `opencode/deepseek-v4.1-flash-free` stays on the direct provider.
- Moving the default model or the agents to the gateway (Q2 — a one-line follow-up plan once it has run a while).
- OpenAI ↔ Anthropic translation in the gateway; Nemotron or DeepSeek as further hops of `smart`; scoping the
  `opencode` pass to named nicknames; the `claude-code` key.

## Risks / open questions

- **Q1 — where the gateway gets the upstream keys.** Recommendation: the environment (`api_key_env`), as written —
  the keys stay in one place, no master key to lose. The vault (master key file + dashboard SET, the guide's route)
  is the alternative, and becomes the right one the day the gateway runs as a systemd unit, which inherits no shell.
- **Q2 — the default model and the agents.** Recommendation: unchanged (`zai-gateway/glm-5.4`,
  `zai-gateway/glm-5.3-flash`). The gateway is a foreground process: while it is down every `gateway*` model fails,
  and the plan/build agents should not depend on a terminal staying open. `gateway-anthropic/glm-5.4` is the
  ready-made target for a later switch — same wire, same limits.
- **Q3 — DeepSeek V4.1.** Recommendation: not in this build unless a paid key is at hand — every DeepSeek line is
  marked "Q3 only". With a key: DeepSeek's official API (`deepseek-flash`, `~/.config/secrets/deepseek_key`), or —
  with an OpenCode Go subscription — Zen's paid `deepseek-v4.1-flash` at `https://opencode.ai/zen/v1` (then under a
  non-catalog variable name, since `OPENCODE_API_KEY` would switch on the whole built-in `opencode` catalog).
- **Q4 — who creates the two local secrets.** Recommendation: the builder, as in step 2 — both are generated on the
  machine, written with mode 600 and never shown. The hand-made commands are given beside it.
- `smart` reaches the cloud: its second hop spends Z.ai credits whenever the first hop fails by connect error, 5xx,
  429, 408 or 600 s without a first byte. Strata runs `--parallel 1`, so a busy Strata makes a second visitor wait
  rather than fail. A 4xx from Strata is passed through, never retried upstream.
- The dashboard logs bodies (`[dashboard] log_bodies = true`, the existing setting): prompts that cross the gateway,
  code included, are readable at `/dashboard` while it runs — behind the admin token, on 127.0.0.1 only.
- NVIDIA logs free-tier I/O (unchanged by the hop); the same will hold for DeepSeek.
- `GATEWAY_KEY` (and `DEEPSEEK_API_KEY` with Q3) are exported to every process started from an interactive bash, like
  the existing keys.
- A nickname renamed in `config.toml` misses in OpenCode until the module follows (a rebuild); a wrong limit only
  moves compaction. The model ids are today's: the first call through the gateway shows the `model` each resolved to.
- A velocity-side failure in the gate is not from this plan.

## After the plan (user)
- [x] Answer Q1–Q4 (or take the recommendations) and approve the section.
  — 2026-12-22: answered and approved — Q1 env, Q2 default/agents unchanged, Q3 DeepSeek skipped, Q4 builder-made
  secrets; phase 1's `omni-apply` was run before this build.
- [x] `omni-apply` — brings this plan (phase 1, `b96e616`, was applied 2026-12-22 before the build).
  — 2026-12-22: run by the user on `df6d22c`; `/run/current-system` = `/tmp/opencode/gw-plan/result`
  (`vvhkhb2yrqm…`, the build after the reviewer's doc fixes); the live `opencode.json` has both providers and all
  seven rows; the default model is still `zai-gateway/glm-5.4`.
- [x] New shell (the export lives in `programs.bash.initExtra`): `echo "${GATEWAY_KEY:+set}"` → `set`;
  `opencode models | grep -E '^gateway(-anthropic)?/'` → the table's rows.
  — 2026-12-22: both hold on the live system (checked by the builder; seven rows).
- [ ] Start the gateway in a terminal of its own and leave it open — from an interactive bash, so the keys are
  exported there:
  `cd ~/github/ngeran/llm-gateway && GATEWAY_ADMIN_TOKEN="$(cat ~/.config/secrets/llm_gateway_admin_token)" ./target/debug/llm-gateway config.toml`
  (the guide's `cargo run -- config.toml` is the equivalent).
- [ ] Dashboard `http://127.0.0.1:8090/dashboard`, token = `cat ~/.config/secrets/llm_gateway_admin_token`:
  Providers tab, `zai` shows `env`.
- [ ] A7: `/models` → `gateway/smart`, a prompt and a tool; `gateway-anthropic/glm-5.4`, a prompt and a tool; both
  show up in the dashboard.
- [ ] (not applicable — Q3 was skipped on 2026-12-22; left for a later DeepSeek plan) With Q3: a key and credit at
  platform.deepseek.com, `(umask 077; cat > ~/.config/secrets/deepseek_key)`,
  paste, Enter, Ctrl-D; a new shell; restart the gateway (it reads its environment at startup).
- [ ] Rollback if wanted: `sudo nixos-rebuild switch --rollback` (both phases' Nix); the gateway config from
  `/tmp/opencode/gw-plan/config.toml.orig`.
- [ ] Commit this plan's files.
  — 2026-12-22: `df6d22c LLM Gateway` holds the build (module, docs, ledger as of step 6). Staged on top of it,
  uncommitted: this ledger's closing lines and the reviewer's two doc fixes (`PLAN.md`,
  `configs/opencode/CONFIGURATION.md`) — the system was applied from that index, so the live docs already have
  them.
- [ ] Move both gateway sections to `docs/plan-archive.md` when A7 (and phase 1's A8) is ticked.
