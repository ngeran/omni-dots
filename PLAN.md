# PLAN — Add mddog and glow, two Markdown viewers (`nixos-btw`)

Status: **in progress (2026-11-29)** — steps below; no `switch` by this session.
Date: 2026-11-29
Session scope: add `mddog` (upstream flake, tag-pinned, with the procps test override) and
`glow` (channel) to the home packages and prove the system builds. **No `switch`** — the user
runs `omni-apply`. Replaces the finished 26.11 upgrade plan (kept in git at `12c9c7b`).

## Goal

`mdd` and `glow` are installed declaratively and survive rebuilds, with nothing else on the
system moving.

## Acceptance criteria

- [ ] `mddog` is a flake input pinned to a release tag and follows the system nixpkgs;
      `flake.lock` gains only that node and its darwin nixpkgs — no other input moves. The tag
      is `v1.5.0` by the fallback rule (v1.6.0 adds a test that hardcodes `/bin/bash`)
- [ ] `nix flake check` passes and the system toplevel builds without sudo
- [ ] the built `mdd` passed upstream's whole test suite inside the Nix build (the override
      puts `ps` in the sandbox) and prints `mdd 1.5.0`
- [ ] the built `mdd` renders a Markdown file headlessly (manifest + PNG tiles, empty stderr)
- [ ] `glow` 3.0.0 is in the built home profile
- [ ] the build log has no new `evaluation warning:` line; a closure diff against the
      baseline (`nix path-info -r` + `comm`) adds only mddog, glow and the rebuilt system
      paths
- [ ] `reviewer` subagent run on the staged diff; findings fixed

## Files to touch

| File | Change |
| --- | --- |
| `flake.nix` | new `mddog` input: `github:qu8n/mddog/v1.5.0`, `inputs.nixpkgs.follows = "nixpkgs"` |
| `flake.lock` | written by `nix flake lock` only (adds the `mddog` node) |
| `modules/apps/mddog.nix` | new home module: upstream `default` package + the procps override |
| `home/default.nix` | import `../modules/apps/mddog.nix` |
| `modules/apps/essentials.nix` | `glow` in the CLI group |
| `CLAUDE.md` | `mddog.nix` in the home-module list (doc sync) |

## Context

Facts verified on 2026-11-29 on this machine:

- mddog (qu8n/mddog, MIT, Rust) renders Markdown as a real page in the terminal through the
  kitty graphics protocol; Ghostty 1.4.0 is the terminal here. It refuses to start inside tmux
  or zellij, which is what `glow` covers (styled text, works anywhere).
- Upstream tags: `v1.6.0` → commit `613da6d3`. The local clone (`~/github/3rdparty/mddog`)
  sits at `v1.5.0`. mddog is not in nixpkgs.
- The documented install (`nix profile add github:qu8n/mddog`) fails on Linux, at 1.5.0 and at
  1.6.0 alike, only in `checkPhase`: 340 + 1 / 358 + 1 tests, the one failure is
  `viewer::link::tests::the_open_command_leads_its_own_process_group`, which runs `ps`; the
  build sandbox has no procps. Upstream's flake has no Nix CI (the author builds on macOS).
- With `pkgs.procps` added to `nativeCheckInputs`, 1.5.0 builds and every test passes. The
  user ran that binary in Ghostty — "worked". That store path
  (`f2yybvs435g3isznc57mbcjsi3gwzfnm-mddog-1.5.0`) has no GC root; the switch replaces it.
- 1.6.0 is a different story: with the same override it compiles on 26.11 and passes 471
  tests, but its new `a_pipe_path_sends_no_resume_report` (tests/help.rs:1239) launches a
  hardcoded `/bin/bash` for a process substitution. This machine's `/bin` holds only `sh`,
  like every NixOS system, so that test cannot pass here at all — sandbox or not.
- `--headless <cols> FILE` is a host-integration mode: it writes PNG tiles to a private temp
  dir, prints one JSON manifest line, then waits for the file to change and exits on SIGTERM.
  It is how the build is verified here; the interactive viewer needs the user's eyes.
- `glow` 3.0.0 is in the locked nixpkgs (`113c6169`). Neither tool is referenced in the repo.
- Repo rules that bind this change: ONE nixpkgs (every input follows it); a flake-backed app
  gets its own module (`netwatch.nix`, `claude.nix`); a plain CLI tool goes in
  `essentials.nix`; `git add` before any check.

## Decision log

- 2026-11-29, user: asked for a good open-source Markdown viewer, tried the built mddog
  ("worked"), then: "I trust your judgment and recommmendation proceed with what is best for
  my system".
- 2026-11-29, build: v1.6.0 fails one test that needs `/bin/bash` → the fallback rule below
  applies; pin `v1.5.0`. Upgrading later = the tag + one more `--skip` (or an upstream fix).

## Locked decisions

| Decision | Choice |
| --- | --- |
| mddog source | upstream flake, `github:qu8n/mddog/v1.5.0`; follows the system nixpkgs (one-nixpkgs rule, like netwatch) |
| why a tag | five-week-old project, one maintainer, a breaking release already — the version moves only when the tag does |
| the `ps` test | `overrideAttrs` adds `pkgs.procps` to `nativeCheckInputs`; the tests keep running (`doCheck = false` rejected) |
| fallback | if 1.6.0 fails for any other reason: pin `v1.5.0`, the revision the user tested — **applied 2026-11-29** (`/bin/bash` test) |
| where | home packages — new `modules/apps/mddog.nix`; `glow` in `essentials.nix` |
| mddog config | none; defaults are what the user tested, `~/.config/mddog` stays unmanaged |
| `switch` | not run by this session; the user runs `omni-apply` |

## Conventions

- The flake reads the git index: `git -C ~/.omni-nix add` before any check. Never `switch`.
- Evaluation check without sudo:
  `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel`.
  Build links go to `/tmp/opencode/mddog-glow/`, not the repo.
- `git` always as `git -C ~/.omni-nix …`.
- Small modules, comments explain why, complete files. `pkgs.stdenv.hostPlatform.system`,
  not the deprecated `pkgs.system`.
- Validate in order: `nix flake check`, then the real build. Fix failures before moving on.
- Run the `reviewer` subagent on `git -C ~/.omni-nix diff --cached` and fix what it finds.

## Steps

### Phase 0 — Baseline

#### 1. HEAD builds
- `nix build --no-link --print-out-paths .#nixosConfigurations.nixos-btw.config.system.build.toplevel`
  with a clean tree; record the path.
- [x] builds — 2026-11-29: `19fwrdgcqz6jax01yi5ab0ma022irhzx-nixos-system-nixos-btw-26.11.20261129.113c616`,
      byte-identical to `/run/current-system`. `diff-closures` (named by the previous plan) is
      no command on this machine and not in the repo — step 9 compares with `nix path-info -r`.

### Phase 1 — Input

#### 2. `flake.nix`: the `mddog` input
- Add the input with its comment block; `git add flake.nix`; `nix flake lock`.
- Check: `git -C ~/.omni-nix diff flake.lock` adds the `mddog` node (`rev 79f8d180…`, the pinned
  tag's rev), its darwin nixpkgs node and the root's `mddog` entry; every other node is
  byte-identical.
- [x] holds — 2026-11-29: `nix flake lock` exit 0 (twice: v1.6.0 first, then v1.5.0 after the
      fallback — only the mddog node's own `locked`/`original` moved). Against HEAD
      `git diff --cached --stat flake.lock` is 39 insertions, 0 deletions: node `mddog`
      (rev `79f8d180`, ref `v1.5.0`, `nixpkgs` follows the root), node
      `nixpkgs-26_05-darwin`, root entry `"mddog"`. Every other node untouched.

### Phase 2 — Packages

#### 3. `modules/apps/mddog.nix` + `home/default.nix`
- New home module (upstream `default` package, procps override, why-comment); import it in
  `home/default.nix`; `git add` both.
- [x] done — 2026-11-29: module created (upstream `default` + overrideAttrs, why-comments),
      imported in `home/default.nix`, both staged.

#### 4. `modules/apps/essentials.nix`: `glow`
- `glow` in the "Modern CLI Alternatives & Utilities" group, one comment on why it is here.
- [x] done — 2026-11-29: `glow` added after `fastfetch` with a three-line comment.

#### 5. `CLAUDE.md`: module list
- `mddog.nix` named in the home-module list (line 33).
- [x] done — 2026-11-29: `mddog.nix` appended to the list with a short gloss.

### Phase 3 — Validation

#### 6. `nix flake check`
- [x] passes — 2026-11-29: exit 0, "all checks passed!"; the log's only warning is the
      standing `Git tree ... is dirty` line.

#### 7. Build the new system
- `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel -o /tmp/opencode/mddog-glow/result`
- Log kept; `grep -c 'evaluation warning'` on it is 0, or every line is one the baseline had.
- [ ] builds without sudo — 

#### 8. The built mddog and glow
- From the result: the `mddog-*` store path; `nix log` of its derivation ends with
  `test result: ok` and `0 failed`; `mdd --version` is `mdd 1.5.0`; headless render of a
  Markdown file (manifest with tiles, empty stderr, exit 0 on SIGTERM, temp dir removed);
  `glow --version` is 3.0.0.
- [ ] holds — 

#### 9. Closure diff
- `comm -13 <(nix path-info -r <baseline> | sort) <(nix path-info -r <new> | sort)` (paths
  added) and `comm -23` (paths gone): only mddog, glow and the rebuilt system/home paths.
- [ ] holds — 

#### 10. Review
- `reviewer` subagent on `git -C ~/.omni-nix diff --cached`; fix findings.
- [x] verdict — 2026-11-29: no blockers, should-fix or nits. It had no shell access, so it
      read the working-tree files; the two things it could not confirm (lock = 39 additions,
      0 deletions; `mddog.nix` staged) were proven here in steps 2 and 6. Nothing to fix.

#### 11. Stop and report
- What the switch will activate, how to roll back, the commit to make. Ask the user to run
  `omni-apply`.
- [ ] user decides — 

## Tests / verification

- No tests beyond the rebuild (repo rule). Proof = `nix flake check` + toplevel build
  + steps 8 and 9.
- After the user's switch: `mdd --version`, `glow --version`, `mdd <file>.md` in Ghostty
  (outside tmux).

## Out of scope

- A `~/.config/mddog/config.toml` (theme, keybindings) — defaults until the user wants more
- nixvim's `render-markdown`, `markdown-preview` and `snacks.image` — unchanged
- Reporting the `ps` test upstream — the user's call
- `omni-update` — the tag URL does not move with it, on purpose

## Risks / open questions

- mddog's flake is written against `nixpkgs-unstable`; with `follows` it builds on 26.11.
  v1.6.0 already proved that (compiled, 471 tests passed, before its `/bin/bash` test failed —
  see Context); the pinned v1.5.0 build is step 7.
- The override stays local until upstream adds procps to its own check inputs. If it does,
  the duplicate entry is harmless; drop the override then.
- mddog's flake carries `nixpkgs-26.05-darwin` as a second lock node — evaluation-time only
  on Linux, nothing of it reaches the system closure.
- Pinned one release behind upstream (1.5.0 against 1.6.0). Moving up is two edits — the tag
  and one more `--skip` in the override — when the user wants it; 1.6.0's extra nine commits
  (1.5.1, a Rex resume command, App/Viewer state refactors, hovered-link URL in the status
  row) touch nothing the user needs today.

## After the plan (user)

1. `omni-apply` (= `sudo nixos-rebuild switch --flake ~/.omni-nix/#nixos-btw`). No reboot needed.
2. Check in a new terminal: `mdd --version` → `mdd 1.5.0`, `glow --version`, `mdd <file>.md`.
3. Rollback: `sudo nixos-rebuild switch --rollback`.
4. Commit: `git -C ~/.omni-nix commit -m "feat(apps): add mddog and glow"` and push.
