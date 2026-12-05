# Plan archive — `omni-nix`

Finished plans, moved here **verbatim** from `PLAN.md` on 2026-12-05 so the live ledger stays
short. Nothing below the rule is edited any more. `PLAN.md` keeps the open boxes of these plans
under "Open items carried over" and links back here for the evidence.

Reading notes:
- `/tmp/opencode/<task>/…` paths are session scratch; they do not survive a reboot.
- "Live" claims (`/run/current-system = …`, generation numbers) were true on the date written.

---

# PLAN — mddog in the ARTCRAFT popup (check-only row) + bump to v1.6.0 (`nixos-btw`)

Status: **built and verified (2026-11-29)** — steps 1–12 done; step 13 (`omni-apply`) and the
commits stay with the user. A follow-up was requested during the session (generic pill icon +
sections in the popup): see "Follow-up" at the end of this file.
Date: 2026-11-29
Session scope: one session — Nix side (omni-nix), plugin side (`~/.config/quickshell`, a
separate repo), gates on both, evidence. `omni-apply` and the commits stay with the user.

## Goal

The ARTCRAFT bar popup reports a new mddog release next to the three ArtCraft apps — same
badge, same notification — as a CHECK-ONLY row (no UPDATE button: bumping mddog is a flake
edit + rebuild, not a download); and the installed mddog moves from v1.5.0 to v1.6.0.

## Acceptance criteria

- [x] A1 `status.json` gets a 4th row `mddog / qu8n/mddog` with `kind: "flake"` and a correct
      installed / latest / state (after the bump: `1.6.0` / `1.6.0` / `current`). The three
      ArtCraft rows keep their data and gain `kind: "appimage"`.
      — 2026-11-29: from source with the activated mdd 1.5.0 → mddog row
      `["flake","1.5.0","1.6.0","outdated"]`, the three apps `kind: "appimage"` with
      unchanged data (`/tmp/opencode/artcraft-mddog/script-test.log`); the BUILT wrapper with
      the result profile first on PATH → `["flake","1.6.0","1.6.0","current"]`. The real
      `~/.local/state/artcraft/status.json` gets the row at step 13 — until then the OLD
      activated script (versions.json is read from the repo at runtime) reports mddog as
      `waiting`: not counted, no notification.
- [x] A2 The popup shows the row as CURRENT | NEW | `UPDATE BY HAND` when outdated, with no
      UPDATE / RETRY button; the summary reads `N UPDATE(S) AVAILABLE`; the pill counts it.
      — 2026-11-29: `tools/lint-qml plugins` exit 0 (a positive control showed the linter
      does catch a bogus property in this file); unit tests 11 passed; bar restarted
      10:23:55 — journal has no artcraft line and no load failure. The look itself: the
      user's eyes (step 13).
- [x] A3 UPDATE ALL stays disabled while mddog is the only outdated row, and `artcraft-upgrade`
      never takes a flake row as a target.
      — 2026-11-29: `artcraft-upgrade` (source and built) with only mddog outdated → no
      target, exit 0; named `artcraft-upgrade mddog` → `==> mddog is flake-pinned: bump its
      tag in flake.nix, then omni-apply` (script-test-run3.log).
- [x] A4 If `mdd` is not installed: no row, no error (the check still succeeds).
      — 2026-11-29: PATH without mdd → `artcraft-check: mddog: 'mdd' is not installed,
      skipping`, `0 update(s) available`, exit 0, 3 rows (script-test-run2.log).
- [x] A5 Gates: `nix flake check` + toplevel build exit 0 (the build runs shellcheck through
      `writeShellApplication`); `tools/run-unit-tests` OK; `tools/check-all` red ONLY at the
      pre-existing loadability stage with the same 5 findings as the baseline log.
      — 2026-11-29: `nix flake check` all checks passed (0 evaluation warnings); toplevel
      build exit 0 → `/nix/store/wjzngj8h5q0xnv6mn5rvlidzm6xav38a-…` (build-2.log), both
      script derivations reference shellcheck; `tools/run-unit-tests` OK (43 suites);
      `tools/check-all` → the same 5 loadability findings as the baseline, nothing else.
- [ ] A6 After omni-apply: the real `status.json` has the row; the bar journal shows no new
      WARN/ERROR; `mdd --version` → `mdd 1.6.0`; the built mddog passed upstream's suite
      (0 failed).
      Known already: the built mddog 1.6.0 suite ran 548 passed / 0 failed / 5 filtered;
      `<result>/etc/profiles/per-user/nikos/bin/mdd --version` → `mdd 1.6.0`.

## Files to touch

| File | Change |
| --- | --- |
| `~/.omni-nix/home/artcraft/versions.json` | add the `mddog` entry: `displayName`, `repo`, `"kind": "flake"`, `"bin": "mdd"` (no version/url/hash → never built here) |
| `~/.omni-nix/home/artcraft/scripts/artcraft-check.sh` | row `kind`; flake rows read the ACTIVATED `<bin> --version`; skip without error while not installed; `kind` in every row |
| `~/.omni-nix/home/artcraft/scripts/artcraft-upgrade.sh` | target selection drops flake rows |
| `~/.omni-nix/home/artcraft/default.nix` | header comment only (document the flake row kind) |
| `~/.omni-nix/flake.nix` | mddog tag v1.5.0 → v1.6.0; comment |
| `~/.omni-nix/flake.lock` | `nix flake lock` (mddog node only) |
| `~/.omni-nix/modules/apps/mddog.nix` | second test override (`--skip=a_pipe_path_sends_no_resume_report`) + comment |
| `~/.omni-nix/CLAUDE.md` | line 33: "one test-deps override" → "two test overrides" |
| `~/.config/quickshell/plugins/nikos.artcraft/lib/artcraft.mjs` | `kind` on normalized rows, `canUpgrade()`, `rowState` → `"manual"` for outdated flake rows |
| `…/nikos.artcraft/lib/artcraft.test.mjs` | unit tests for the above |
| `…/nikos.artcraft/ArtcraftPanel.qml` | `upgradable` list, UPDATE BY HAND / CHECK FAILED labels, NEW colour, footer text, UPDATE ALL enabled rule |
| `…/nikos.artcraft/manifest.json` | description only |
| `~/.config/quickshell/bar/CLAUDE.md` | ArtCraft bullet mentions the mddog row |
| `~/.omni-nix/PLAN.md` | this file |

## Context

- ARTCRAFT popup = Quickshell plugin `nikos.artcraft` (the only copy lives in
  `~/.config/quickshell/plugins/`, the repo's own dir — edits are live, the bar hot-reloads on
  every save). Its service runs `artcraft-check` (boot, every 6 h, on open when stale) and
  watches `$XDG_STATE_HOME/artcraft/status.json`. `artcraft-check` is packaged from
  `home/artcraft/scripts/artcraft-check.sh` by `home/artcraft/default.nix`
  (`writeShellApplication`, so the toplevel build runs shellcheck on it).
- mddog is pinned as a flake input (`github:qu8n/mddog/v1.5.0`), consumed by
  `modules/apps/mddog.nix`. Its releases carry only `mdd-<os>-<arch>.tar.gz` assets, no
  AppImage — so the existing `releases?per_page=1` query yields `1.6.0` the same way it does
  for the ArtCraft apps, but nothing can be downloaded. Hence: check-only.
- "Installed" for a flake row = what the ACTIVATED binary prints (`mdd --version` →
  `mdd 1.5.0`; the version is the last word). `installed.json` only lists apps this module
  builds, so it cannot answer for mddog.
- `artcraft-upgrade` picks its targets from `status.outdated`; without a filter it would try
  to download a nonexistent AppImage for mddog and then rebuild the system.
- v1.6.0's test suite adds `a_pipe_path_sends_no_resume_report` (tests/help.rs), which spawns
  a hardcoded `/bin/bash` — NixOS has only `/bin/sh`, so the spawn fails before the test can
  assert. Upstream's own `checkFlags` skip four macOS-only tests with `--skip=<name>`; a fifth
  skip is the consistent fix. With it: 470 passed / 0 failed / 5 filtered expected.
- Baseline `tools/check-all` BEFORE any edit (log
  `/tmp/opencode/artcraft-mddog-checkall-baseline.log`, exit 1): red only at `QML loadability
  (fatal subset)` with 5 pre-existing findings (`Ui/PluginPopup.qml:66:13` + `67:13`,
  `Ui/QsPanel.qml:26:13`, `components/TrayCard.qml:32:13` + `33:13`, all "Could not find
  property top/bottom"). Every other stage OK (43 unit-test suites).
- Current system: `/run/current-system` =
  `/nix/store/7fcghl9ychlz5kb22bhxncfp78klbggj-nixos-system-nixos-btw-26.11.20261129.113c616`
  (mddog 1.5.0). `~/.omni-nix` HEAD 406e869, `~/.config/quickshell` HEAD 11e9531, both clean.
- Shell tool quirk: commands containing `{` or `}` are rejected by the command scanner →
  jq object construction goes in script files, not inline.
- `notify-send` and `shellcheck` are not on the session PATH; the BUILT `artcraft-check`
  wrapper prepends libnotify, so running the built wrapper sends a real notification whenever
  the count changes → run it against a pre-seeded temp `status.json` (`{"count":1}`), or run
  the script SOURCE under the session PATH.

## Decision log

- "the .config/quickshell we have a the fucntionality to check for updated on ARTCRAFT so we
  cab be up to date can we add the mmdog in the same popup ?" — the request.
- Plan presented with two questions ("Shall I proceed? And do you want the 1.6.0 bump
  included?"). Answer: "yes bump to 1.6.0 - In your expert opinion what is the best way to
  keep up with the mddog updates ?  be honest but also creative" → proceed with the check-only
  row AND bump the pin to v1.6.0; the keep-up question gets answered in the final report.

## Locked decisions

| Decision | Value | Why |
| --- | --- | --- |
| Row kind | `kind: "appimage"` (default) / `"flake"` in versions.json + every status row | one status shape, two behaviours; old rows without `kind` stay appimage |
| Installed version of a flake row | last word of `<bin> --version` | the activated binary is the truth, as `installed.json` is for the AppImages |
| Not installed | `continue` — no row, no error | mddog must not break the check on a machine without it |
| UPDATE for mddog | out of scope (check-only) | a bump rewrites flake.nix + relocks + rebuilds; a failed build would leave the checkout bumped but broken. Offered as a follow-up (`mddog-bump` canary) |
| Plugin / popup name | stays ARTCRAFT | renaming is unrelated churn |
| v1.6.0 bump | tag `github:qu8n/mddog/v1.6.0` + `--skip=a_pipe_path_sends_no_resume_report` | user-approved; same form as upstream's own skips |
| Release URL for mddog | `""` (no AppImage) | the popup only shows it for downloads; fine for a check-only row |

## Conventions

- omni-nix: `git -C ~/.omni-nix add` before any check (flakes read the index); `nix flake
  check` first, then the toplevel build WITHOUT sudo, result link under `/tmp/opencode/`;
  `reviewer` subagent on the diff; the USER runs `omni-apply`; rollback
  `sudo nixos-rebuild switch --rollback`. The user commits.
- quickshell: gate `tools/check-all` compared against the baseline log (same 5 pre-existing
  findings); `tools/run-unit-tests` for the `.mjs` logic; ES5-style `.mjs`, 4-space indent,
  ASCII user-facing strings, no new dependencies; no bar restart needed (hot reload) and
  never pop the popup while the user is working — proof comes from files, gates and journal.
- Match the surrounding code's style; no new patterns; complete files when rewriting.

## Steps

### Phase 0 — Baseline

#### 1. Capture the state before any edit
- `tools/check-all` in `~/.config/quickshell` → log
  `/tmp/opencode/artcraft-mddog-checkall-baseline.log` (exit 1, only the 5 pre-existing
  loadability findings).
- Record `/run/current-system` (7fcghl9y…, mddog 1.5.0) for the closure diff.
- [x] done — 2026-11-29: baseline log captured, 5 findings, 43 suites OK; both repos clean.

### Phase 1 — Nix side (`~/.omni-nix`, live after omni-apply)

#### 2. versions.json + the two scripts + default.nix header
- `versions.json`: append the `mddog` entry (`displayName`, `repo`, `kind: "flake"`,
  `bin: "mdd"`). `ready` (needs hash + url) skips it → never built, never in installed.json.
- `artcraft-check.sh`: `kind` per entry (default appimage); flake rows: `bin` lookup, skip
  when not installed, `current` = last word of `<bin> --version`; `kind:$kind` in every row
  (missing-repo row, curl-failure row, normal row); flake state: outdated when
  `current` ≠ `latest`, never "waiting".
- `artcraft-upgrade.sh`: both target selections filter out `kind == "flake"`; usage + header.
- `default.nix`: header comment documents the flake row kind.
- [x] verify: step 5 (scripts run from source) and the shellcheck inside the step-7 build.
      — 2026-11-29: six from-source cases in script-test-run3.log (normal, broken binary,
      silent binary, empty bin, named upgrade, live state untouched); shellcheck proven at
      derivation level (both script derivations reference it; no excludeShellChecks).

#### 3. Bump mddog to v1.6.0 (flake.nix, mddog.nix, CLAUDE.md)
- `flake.nix`: drop the 5 "Pinned to v1.5.0…" lines; the paragraph now says two test
  overrides and that the ARTCRAFT popup reports newer releases; `url = "github:qu8n/mddog/v1.6.0"`.
- `modules/apps/mddog.nix`: `checkFlags = (old.checkFlags or [ ]) ++ [ "--skip=a_pipe_path_sends_no_resume_report" ]`
  with a why-comment; header mentions the popup.
- `CLAUDE.md` line 33: "the one test-deps override" → "the two test overrides".
- [x] verify: `nix flake lock` moves only the mddog node (plus its darwin nixpkgs node if
      upstream's lock moved); `nix flake check` exit 0.
      — 2026-11-29: lock diff = the mddog node only (rev 613da6d…, ref v1.6.0; darwin node
      unchanged); `nix flake check` passed.

#### 4. Stage, relock, check
- `git -C ~/.omni-nix add home/artcraft/versions.json home/artcraft/scripts/artcraft-check.sh
  home/artcraft/scripts/artcraft-upgrade.sh home/artcraft/default.nix flake.nix
  modules/apps/mddog.nix CLAUDE.md PLAN.md` → `nix flake lock` → `git diff --cached flake.lock`
  → `nix flake check`.
- [x] verify: lock diff touches only `mddog` (+ `nixpkgs-26_05-darwin`); "all checks passed!".
      — 2026-11-29: 4 insertions / 4 deletions in flake.lock, all in the mddog node;
      "all checks passed!" (re-run after the review fixes too).

#### 5. Toplevel build (background, logged)
- `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L
  -o /tmp/opencode/artcraft-mddog/result` (cwd `~/.omni-nix`, log
  `/tmp/opencode/artcraft-mddog/build.log`). Full Rust recompile expected: the override
  changed.
- [x] verify: exit 0; mddog-1.6.0 store path; every `test result:` line 0 failed.
      — 2026-11-29: exit 0; mddog-1.6.0 = `/nix/store/jchakidaz4rb7yz9dr2pcjfr1axyivxg-
      mddog-1.6.0`; 12 `test result:` lines ok — 548 passed / 0 failed / 5 filtered (build.log).
      Rebuilt after the review fixes (build-2.log): exit 0, mddog reused.

### Phase 2 — Plugin side (`~/.config/quickshell`, live on save)

#### 6. Logic + unit tests (`lib/artcraft.mjs`, `lib/artcraft.test.mjs`)
- `normalizeApp` gains `kind` (default `"appimage"`); new `canUpgrade(app)`; `rowState`
  returns `"manual"` for an outdated flake row (error stays error); both exported.
- Tests: kind default; outdated flake → `"manual"`, flake error → `"error"`, appimage
  outdated → `"update"`; `canUpgrade` false for flake, true for appimage.
- [x] verify: `node plugins/nikos.artcraft/lib/artcraft.test.mjs` → all `ok`, `N passed`.
      — 2026-11-29: `artcraft.test: 11 passed`.

#### 7. Panel (`ArtcraftPanel.qml`)
- `upgradable` property (outdated rows `canUpgrade` accepts); NEW column accent for
  `"manual"` too; `UPDATE BY HAND` label (warning colour) for `manual`; `CHECK FAILED` label
  (error colour) for a flake error row; RETRY hidden for flake rows; footer text chain;
  UPDATE ALL `enabled: panel.upgradable.length > 0 && !panel.upgrading`.
- [x] verify: `tools/lint-qml` → only the 5 pre-existing findings.
      — 2026-11-29: NOTE `tools/lint-qml` lints `bar settings` by default; plugins/ is
      opt-in → `tools/lint-qml plugins` exit 0, no findings; `tools/check-all` loadability
      stage: only the same 5 baseline findings.

#### 8. Manifest + bar docs
- `manifest.json` description mentions the check-only flake rows; `bar/CLAUDE.md` ArtCraft
  bullet mentions the mddog row.
- [x] verify: `tools/check-all` → identical to the baseline (same 5 findings, nothing else red).
      — 2026-11-29: checkall.log vs `/tmp/opencode/artcraft-mddog-checkall-baseline.log` →
      IDENTICAL-FINDINGS.

### Phase 3 — Script proof from source (no notification, live state untouched)

#### 9. Run the new check + upgrade scripts against a temp state dir
- Env: `XDG_STATE_HOME=/tmp/opencode/artcraft-mddog/state`,
  `ARTCRAFT_VERSIONS_FILE=~/.omni-nix/home/artcraft/versions.json`,
  `ARTCRAFT_INSTALLED_FILE=~/.local/state/artcraft/installed.json`; session PATH (has mdd,
  jq, curl; no notify-send).
- Expect: `artcraft-check: 1 update(s) available`; mddog row installed `1.5.0` (the activated
  binary), latest `1.6.0`, state `outdated`, kind `flake`; the three ArtCraft rows
  `kind: "appimage"`, state unchanged.
- PATH without `mdd` → no mddog row, check still succeeds.
- Upgrade script: shim dir first on PATH whose `artcraft-check` runs the NEW source;
  `ARTCRAFT_SWITCH=/bin/false`; only mddog outdated → `==> everything is up to date`, exit 0.
- [x] verify: outputs above, captured in `/tmp/opencode/artcraft-mddog/`.
      — 2026-11-29: script-test.log, script-test-run2.log, script-test-run3.log (the last one
      adds the reviewer's cases: broken / silent / missing `bin` → error row).

### Phase 4 — Evidence + review

#### 10. Evidence from the build
- `mdd --version` from `<result>/etc/profiles/per-user/nikos/bin/` → `mdd 1.6.0`.
- The BUILT `artcraft-check` wrapper against the pre-seeded temp `status.json`
  (`{"count":1}`) → the 4th row, no notification.
- Closure diff vs `/run/current-system` (`nix path-info -r` + `comm`).
- [x] verify: outputs recorded.
      — 2026-11-29: `mdd 1.6.0` from the result profile; BUILT check against a pre-seeded
      `{"count":1}` temp status → mddog row present, no notification; closure 2459 → 2459
      paths, 14 added / 14 gone (mddog-1.6.0, artcraft-check, artcraft-upgrade,
      artcraft-check.service + the rebuilt system paths), +50 KB.

#### 11. `reviewer` subagent on both diffs
- [x] verify: no blockers / should-fix left unaddressed.
      — 2026-11-29: no blocker; 2 should-fix (broken/silent binary → error row; empty `bin`
      → error row) and nits 1–3 fixed and re-proven (script-test-run3.log); nit 4 cleared —
      that Text is the NEW version column, where accent for `manual` is intended.

#### 12. Tick this plan
- [x] verify: every box above carries its evidence.
      — 2026-11-29: done 10:28.

### Phase 5 — User

#### 13. omni-apply, then look
- The user runs `omni-apply`; then: real `~/.local/state/artcraft/status.json` has the
  mddog row as `current` (1.6.0); `journalctl --user -u quickshell-bar` shows no new
  WARN/ERROR; the popup lists `mddog` with CURRENT.
- [ ] verify: user's eyes + the status file.

## Tests / verification

- `nix flake check` (after `git add`) — must pass.
- `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/artcraft-mddog/result`
  — exit 0; `grep 'test result:'` in the log shows 0 failed for mddog's suites; the
  shellcheck run inside `writeShellApplication` passes (a shellcheck failure fails the build).
- `node plugins/nikos.artcraft/lib/artcraft.test.mjs` — unit tests.
- `tools/check-all` — same 5 pre-existing findings as the baseline log, nothing new.
- Scripts from source: step 9.
- Built wrapper: step 10 (pre-seeded `{"count":1}` so the notification does not fire).

## Out of scope

- An UPDATE button for mddog / an automated `mddog-bump` (canary build → bump → apply):
  offered as the next plan.
- Upstream reports (procps in `nativeCheckInputs`; the hardcoded `/bin/bash` test).
- nixpkgs packaging of mddog.
- Renaming the plugin / popup (stays ARTCRAFT).
- Committing in either repo (the user does).

## Risks / open questions

- The badge would light up on the first check after the plugin edit (installed 1.5.0 vs
  latest 1.6.0) until omni-apply activates the bump — then the row reads CURRENT.
- The bar hot-reloads on every plugin save → it blinks while the plugin files are edited.
- `--version` parsing takes the last word; true for `mdd 1.5.0`. A future mddog that prints
  more would need a tweak.
- One more GitHub API request per check (4 instead of 3; unauthenticated limit 60/h, timer
  every 30 min) — fine.
- A later mddog release that again fails to build on NixOS is caught by the popup row only as
  "UPDATE BY HAND" — the bump itself (and its build) stays a manual, verified step.

## After the plan (user)

- `omni-apply` (everything is already built and in the store).
- Commit in `~/.omni-nix` (this PLAN.md included) and in `~/.config/quickshell`.
- Open the ARTCRAFT popup: `mddog` row present, CURRENT.
- Rollback if needed: `sudo nixos-rebuild switch --rollback`.

## Follow-up — generic pill icon + sections (approved and built 2026-11-29)

User, verbatim: "we can change the bar icon to somting more generic software related and also
inside the popup we can section the apps because we may add more apps in the future".

Proposal delivered (the user then chose the `package_up` alternative, see below):

- Rest icon of the pill (and the popup title icon): `package` U+F03D3 (alternatives `apps`
  U+F003B, `package_up` U+F03D5). All three are in JetBrainsMono Nerd Font (cmap probed)
  and unused elsewhere in the bar; `refresh` U+F0450 and `cog` U+F0493 are taken.
- Sections derived from `kind` (new `A.sections(apps)` in `lib/artcraft.mjs`, unit-tested):
  `APPLICATIONS` (appimage rows) and `FLAKE-PINNED` (flake rows), a caption + count per
  section, empty sections hidden, any future kind gets its own caption automatically.
  The panel's row Repeater nests under a section Repeater; the column header stays once.
- Open questions put to the user: popup title (`ARTCRAFT` → `SOFTWARE UPDATES`?), summary
  wording (`ALL APPS CURRENT`), section titles.

Files (all `~/.config/quickshell`, live on save): `plugins/nikos.artcraft/BarWidget.qml`,
`ArtcraftPanel.qml`, `lib/artcraft.mjs`, `lib/artcraft.test.mjs`, `bar/CLAUDE.md` (`manifest.json` was listed but
needs no change: its description stays true). Gates: the unit test, `tools/lint-qml plugins`, `tools/check-all` =
baseline, ONE bar restart + journal check.

User's answer, verbatim: "1. package_up U+F05D5 → U+F03D5 , 2 . SOFTWARE , 3. Yes" — icon `package_up` U+F03D5,
popup title `SOFTWARE`, captions `APPLICATIONS` / `FLAKE-PINNED`, summary "EVERYTHING CURRENT".

#### F1. `lib/artcraft.mjs`: `sections(apps)` + unit test
- [x] `node plugins/nikos.artcraft/lib/artcraft.test.mjs` → `artcraft.test: 12 passed` — 2026-11-29: new case covers
      the fixed order, rows keeping their order, empty kinds left out, untitled kinds sorted after the titled ones.
#### F2. `ArtcraftPanel.qml`: section Repeater with a caption per kind; summary wording
- [x] `tools/lint-qml plugins` exit 0 — 2026-11-29 (plugins/ is opt-in for `tools/lint-qml`); the row delegate was
      re-indented by a script (`/tmp/opencode/artcraft-mddog/followup.py`), the whitespace-insensitive diff read.
#### F3. `BarWidget.qml`: rest icon + popup icon, title; `bar/CLAUDE.md` line 118
- [x] glyph + gates — 2026-11-29: written as `"\u{f03d5}"`. U+F03D5 is an astral (plane 15) code point: my first
      write used the 4-digit form `"\uf03d5"`, which decodes to U+F03D + a literal "5" — caught by
      `glyphcheck.mjs` before the restart and fixed (the repo's own rule, see `nikos.wireguard/lib/glyphs.mjs`).
      Font coverage: `cmap.py … f03d5` → `U+F03D5 present` (JetBrainsMono Nerd Font).
      `tools/check-all`: exit 1, 16 OK stages, the same 5 pre-existing loadability warnings as the baseline
      (`checkall-3.log`, IDENTICAL-FINDINGS).
#### F4. omni-nix comments name the popup SOFTWARE (`flake.nix`, `modules/apps/mddog.nix`; comment-only)
- [x] nothing to rebuild — 2026-11-29: staged; `nix eval …toplevel.drvPath` = `k14l56ianrfn156pq3ga0n2zs9y7jqd6-…drv`
      = the derivation of the built result, so the built system is exactly what the tree produces.
#### F5. ONE bar restart + journal check
- [x] clean — 2026-11-29: `systemctl --user restart quickshell-bar` at 10:31:37 → active, PID 179606, NRestarts 0;
      the 4 plugin mount lines; the only WARN is the pre-existing `BarSection … cellInfos` binding loop
      (`styles/vector/Scene.qml`, untouched); no artcraft error lines.
- [x] second restart for the F6 fix — 2026-11-29: 10:36:20 (PID 183715, NRestarts 0, same clean journal). The
      config watcher did NOT reload on the QML/.mjs edits (PID stayed 179606 from 10:31:37 to 10:36:20), and
      the live popup was showing the unstretched rows of the F6 blocker, so the fix needed a restart to land.
#### F6. Reviewer on the follow-up diff
- [x] 1 BLOCKER + 1 SHOULD-FIX + 1 NIT, all fixed — 2026-11-29 (session ses_dd8107413ffeDKuTbnO8vHnjQI):
      - BLOCKER: the row delegate kept `Layout.fillWidth: true`, but its parent is now the plain `Column`
        positioner of the section, where `Layout.*` is inert — the rows (and the STATUS column, which fills the
        rest of the row) were no longer stretched to the panel width. Fixed with `width: parent.width` on the
        row delegate (the section itself is still stretched by `Layout.fillWidth` in the panel `ColumnLayout`),
        and the inner delegate re-indented to its real depth (`/tmp/opencode/artcraft-mddog/fix-rows.py`; it had
        been written 4 spaces short).
      - SHOULD-FIX: `sections()` looked rows up on a `{}` — a kind spelled like an Object member
        (`toString`, `constructor`, `__proto__`) would have thrown or vanished. Fixed: `Object.create(null)`
        for the buckets and an own-property check for the title.
      - NIT: `sections()` normalizes rows that are already normalized → idempotency is now asserted.
      Re-verified after the fixes: `artcraft.test: 12 passed` (2 new assertions), `tools/lint-qml plugins` exit 0,
      `tools/check-all` IDENTICAL-FINDINGS vs the baseline (`checkall-4.log`).
#### F7. The user looks at the pill and the popup
- [ ] the pill shows the package-up glyph; the popup is titled SOFTWARE with `APPLICATIONS (3)` and
      `FLAKE-PINNED (1)` (mddog reads WAITING FOR ASSET until omni-apply, CURRENT 1.6.0 after it).

---

# PLAN — Starship: the `🌐 <hostname>` label in every shell on `nixos-btw`

Status: **built, committed and applied (2026-12-04)** — a separate plan appended below the mddog one, which
stays as it is. The user committed as `94a85c9 Starship Remote Fix` and ran `omni-apply`; what is left is the
look in a real new terminal window (S4, the user's eyes).
Date: 2026-12-04
Session scope: one small config change in `modules/apps/essentials.nix`; gates + evidence. `omni-apply` and
the commit stay with the user.

## Goal

The nixos-btw prompt starts with `🌐 nixos-btw` at the desktop too, not only inside an ssh session: one
prompt everywhere, `🌐 nixos-btw ~ ❯`.

## Background (2026-12-04, the review that led here)

User, verbatim: "I would like you to review the spaceship confiruration. When I remote ssh to another machinne
I only see prompt and not something like this 🌐 nixos-btw ~ ❯" (then: "apologies I ment starship"), and
after the diagnosis the choices "Globe + name everywhere" and "Now, in this session".

- Not a bug. `hostname.ssh_only = true` (essentials.nix) draws the label only when `SSH_CONNECTION` /
  `SSH_CLIENT` / `SSH_TTY` is set — a documented choice in the comment above it.
- Rendered with the deployed `~/.config/starship.toml`: without ssh variables → `~ ❯`; with
  `SSH_CONNECTION` → `🌐 nixos-btw ~ ❯`. Upstream Omarchy's `starship.toml` is identical minus the
  `[hostname]` block.
- `$ssh_symbol` is empty outside an ssh session: `ssh_only = false` with the unchanged format renders
  `nixos-btw ~ ❯` locally. So the globe has to be written literally to show up everywhere.
- Out of scope: a label-less prompt on a machine ssh'd INTO from nixos-btw comes from that machine's own
  Starship config. Nothing in this repo changes another machine's prompt. Confirmed 2026-12-04 for the
  machine the user actually meant, `nikos@10.0.0.59` (Omarchy): its stock `~/.config/starship.toml` has no
  `[hostname]` section and no `$hostname` in `format`, so it shows `~ ❯` locally and over ssh. The fix lives
  on that machine (see "Omarchy laptop" below); tested here on a byte-exact copy of upstream's config
  (`/tmp/opencode/starship-hostname/laptop-test.toml`): `🌐 <hostname> … ❯` with and without ssh variables.

## Acceptance criteria

- [x] P1 The BUILT `starship.toml` has `ssh_only = false` and the literal-globe format, and renders
      `🌐 nixos-btw … ❯` both with and without ssh variables.
      — 2026-12-04: the built system's `home-manager-files/.config/starship.toml`
      (`/nix/store/s26vspw5vkhlifid76l8qcbn8qki0ma6-…`) differs from the deployed one in exactly those 2
      lines; `starship prompt` from it: without `SSH_CONNECTION`/`SSH_CLIENT`/`SSH_TTY` → `🌐 nixos-btw ~ ❯`,
      with `SSH_CONNECTION=1` → the same.
- [x] P2 Gates: `nix flake check` + toplevel build (no sudo) exit 0.
      — 2026-12-04: `nix flake check` exit 0, "all checks passed!" (flake-check.log); build exit 0 →
      `/nix/store/dz1ranacmy1gfkr6yv75wr615qaanasn-nixos-system-nixos-btw-26.11.20261129.113c616`
      (`/tmp/opencode/starship-hostname/result`, build.log). Closure diff vs `/run/current-system`: 8 store
      paths added / 8 removed, all derived from the starship config — no other package changes.
- [ ] P3 After `omni-apply` (user): a NEW local terminal shows `🌐 nixos-btw ~ ❯`; an ssh login still does.
      — 2026-12-04, after the user's `omni-apply`: `/run/current-system` =
      `/nix/store/dz1ranacmy1gfkr6yv75wr615qaanasn-nixos-system-nixos-btw-26.11.20261129.113c616` (the build of
      this plan; the committed tree evaluates to the same path); deployed `~/.config/starship.toml` →
      `/nix/store/2pq0km0zfgd476z17y8hx40gr1awh9yx-starship-config` renders `🌐 nixos-btw ~ ❯` with and without
      ssh variables; a fresh interactive login shell in a local environment (`TERM=xterm-ghostty`, no ssh
      variables) has `starship_precmd` defined. NOT observed: a real new terminal window (none was open) — S4.
      The user's own evidence after applying: `🌐 nixos-btw .omni-nix main ❯` on nixos-btw.

## Files to touch

| File | Change |
| --- | --- |
| `~/.omni-nix/modules/apps/essentials.nix` | `hostname`: `ssh_only = true` → `false`; format `"[$ssh_symbol$hostname]($style) "` → `"[🌐 $hostname]($style) "`; the comment rewritten to say why |

## Steps

#### S1. Edit `hostname` in `modules/apps/essentials.nix`; render both cases from a copy of the real config
- [x] edit + render — 2026-12-04: 2 settings + the comment changed; rendered from a copy of the deployed
      config (`/tmp/opencode/starship-optB.toml`) and, after the build, from the BUILT file: `🌐 nixos-btw ~ ❯`
      locally and over ssh. Control (`starship-optC.toml`: `ssh_only = false` with the old format) →
      `nixos-btw ~ ❯` locally, which is why the globe is written literally.
#### S2. Gates: `git add` the file, `nix flake check`, toplevel build into `/tmp/opencode/starship-hostname/result`
- [x] gates — 2026-12-04: `nix flake check` exit 0, toplevel build exit 0; logs in
      `/tmp/opencode/starship-hostname/`. The file was staged so the commit would have it — not because the
      flake needs it: on Nix 2.35.6 a flake copies tracked files from the WORKTREE (the index only lists which
      files are tracked; checked with `builtins.getFlake` → the evaluated `-source` tree). The unstaged,
      unrelated `home/artcraft/versions.json` bumps were therefore in the evaluation too; the closure diff (P2)
      shows the running system already had exactly those apps. They went into the user's commit `94a85c9`.
#### S3. Reviewer on the diff
- [x] 1 NIT, fixed — 2026-12-04 (session ses_dbed69de2ffe3IzwQ99vrytBhk): no BLOCKER, no SHOULD-FIX. NIT: the
      S2 line said "the flake reads the index" — imprecise (see S2), reworded after checking the evaluated
      source tree. The reviewer could not byte-diff the old PLAN.md content (no shell): closed here — the first
      378 lines are identical to `d90419e:PLAN.md` (`cmp`), `git diff d90419e 94a85c9 --numstat` → PLAN.md
      72 added / 0 removed, essentials.nix 8 added / 7 removed.
#### S4. The user applies and looks
- [ ] `omni-apply` done 2026-12-04 (`/run/current-system` = the build of this plan); open: the look in a new
      local terminal window and in an ssh login — the user's eyes

## Omarchy laptop (`nikos@10.0.0.59`) — handed to the user 2026-12-04, not part of this repo

User, verbatim after applying: "did not work 🌐 nixos-btw .omni-nix main ❯ ssh nikos@10.0.0.59 … ~ ❯" — the
label-less prompt is the laptop's own stock Omarchy config (see Background). Commands for a shell ON the
laptop (run ONCE; same look as nixos-btw: globe + name everywhere):

    sed -i 's|^format = "\[\$directory|format = "$hostname[$directory|' ~/.config/starship.toml
    printf '\n[hostname]\nssh_only = false\nformat = "[🌐 $hostname]($style) "\nstyle = "bold yellow"\n' \
      >> ~/.config/starship.toml

- Takes effect at the next prompt (Starship re-reads the config every time).
- Globe + name only over ssh instead: `ssh_only = true` and `format = "[$ssh_symbol$hostname]($style) "`.
- A first attempt had a stray `^` in the sed REPLACEMENT → `^format = …`, an invalid TOML key; Starship then
  prints `ERROR … Unable to parse the config file` and falls back to its default prompt. Caught by rendering
  the result here before the commands were given out.
- Rollback: restore the line to `format = "[$directory$git_branch$git_status]($style)$character"` and delete
  the appended `[hostname]` block (last 5 lines).
- Run the two commands ONCE (the exact lines above were re-run on a fresh copy of upstream's file,
  `t2.toml`: one changed `format` line, one appended block, `🌐 nixos-btw … ❯` with and without ssh
  variables). A second run (`t3.toml`) appends a second `[hostname]` block: Starship then prints
  `ERROR … Unable to parse the config file … duplicate key` and falls back to its default prompt. If that
  happens, delete BOTH appended blocks (the last 10 lines) instead of 5.
- Upstream facts checked the same day: `config/starship.toml` (no hostname), `install/config/config.sh`
  (`cp -R ~/.local/share/omarchy/config/* ~/.config/` → `~/.config/starship.toml` is a plain copy).
  Upstream now lives at `omacom/omarchy` (default branch `quattro`): its `bin/omarchy-update` copies no
  shipped config, so an update should leave the edit alone; `omarchy reinstall-configs` (resets from
  `/etc/skel`) and `omarchy refresh-config starship.toml` (backup as `.bak.<timestamp>`) do replace the
  file. The numbered migration scripts were not audited, and the laptop's Omarchy version is unknown.

## After the plan (user)

- [x] `omni-apply` — done 2026-12-04.
- [x] Commit in `~/.omni-nix` — `94a85c9 Starship Remote Fix`; the ledger edits made after it are uncommitted.
- Rollback: `sudo nixos-rebuild switch --rollback` (or set `ssh_only = true` again).

---

# PLAN — nix-community cache: the trusted key that never matched the cache

Status: **applied 2026-12-04 08:40 and verified live; key fix committed in `95368ff`, comment reword in
`9caaee9`** — a separate plan appended below the Starship one, which stays as it is.
Date: 2026-12-04
Session scope: one key in `core/default.nix`; gates + evidence.

## Goal

No more `warning: ignoring substitute for '/nix/store/<hash>-source' from 'https://nix-community.cachix.org',
as it's not signed by any of the keys in 'trusted-public-keys'` on `omni-apply` and `nix flake check`.

## Background (2026-12-04, checked before touching anything)

User, verbatim, with the `omni-apply` output pasted (7 such warnings): "I am also getting these warnings can
you fix them"; then the choice "Replace key, apply now".

- One place configures the cache and its key: `core/default.nix` (`nix.settings`). The generated
  `/etc/nix/nix.conf` shows the same two values. No `~/.config/nix/nix.conf`, no `nixConfig` in the flake,
  `accept-flake-config = false`.
- The key in the repo (since `3e447ce`, 2026-08-08),
  `nix-community.cachix.org-1:mB9FSh9qfPWdQMj6QzdK7H6YhKSpexVfOlIVS+gzrfY=`, is not the key the cache signs
  with. The cache publishes `nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=`
  (https://nix-community.org/cache and the Cachix API record of the cache, field `publicSigningKeys`).
- Proof with Nix's own verifier, offline: one narinfo + nar of the cache saved in `/tmp/opencode/nbcache/`;
  `nix store verify --store file:///tmp/opencode/nbcache --option trusted-public-keys <key> <path>` →
  published key: exit 0; repo key: "path … is untrusted", exit 2.
- The warned paths are flake inputs that nix-community caches — stylix, nixvim, flake-parts (both revisions),
  flake-utils, systems, base16 — matched by `narHash` (narinfo `NarHash` == the node's `narHash` in
  `flake.lock`). Nix 2.35.6 tries to substitute a locked input first and falls back to GitHub when that
  fails (`--debug`: "substitution of input 'github:nix-community/stylix/…' failed … no substituter that can
  build it", then the GitHub fetch). So the warnings were harmless and the builds correct; the cache was
  just never used.
- Live, through the daemon, the key passed for one command only: `nix flake check` with the repo key →
  4 warnings, "all checks passed!" (`/tmp/opencode/flake-check-baseline.log`); the same command with the
  published key added through `--option trusted-public-keys …` → 0 warnings, `copying path '…-source' from
  'https://nix-community.cachix.org'` ×4 (stylix, nixvim, flake-parts ×2), "all checks passed!"
  (`/tmp/opencode/flake-check-newkey.log`). Those four paths are in the local store since then, which is
  why the warning count of `nix flake check` is no longer a discriminating check — N1 and N3 are.

## Acceptance criteria

- [x] N1 The BUILT `/etc/nix/nix.conf` carries the published key (and no longer the old one), and that exact
      value passes Nix's verifier against the live cache.
      — 2026-12-04: the built `etc/nix/nix.conf`, line 16, carries the published key and not the old one;
      that exact value, cut from the file, handed to `nix store verify --store https://nix-community.cachix.org/
      --no-contents` → base16's source verifies (exit 0) — the path the live config still calls "untrusted".
- [x] N2 Gates: `nix flake check` + toplevel build (no sudo) exit 0.
      — 2026-12-04: both exit 0 (T2).
- [x] N3 After `omni-apply` (user): `nix store verify --store https://nix-community.cachix.org/ --no-contents
      /nix/store/zakpbz2ymns1xpzfdiap9j6s4hyd4h38-source` (base16's source, in the cache) exits 0 with the live
      `/etc/nix/nix.conf`. Baseline with the old key: "path … is untrusted", exit 2 (2026-12-04). `omni-apply` runs
      under the daemon it is about to replace, so the applying run itself may still print the warning; the first
      nix command after it prints none.
      — 2026-12-04, after the user's `omni-apply` (switch at 08:40:24, daemon restarted 08:40:25,
      `/run/current-system` = the `y2k8r3q6…` build, `/etc/nix/nix.conf` line 16 carries the new key): the
      verify command exits 0. The situation the warning came from, replayed live: `nix copy --from
      https://nix-community.cachix.org <base16's source>` → "copying path … from
      'https://nix-community.cachix.org'", exit 0, 0 warnings (`copy-live.log`); the same copy with the old
      key forced back through `--option trusted-public-keys` → "error: cannot add path … because it lacks a
      signature by a trusted key", exit 1 (`copy-oldkey.log`). The cache is used now, not just tolerated.
      base16's source is in the local store since that test. `nix flake check --debug` proves nothing here:
      it never asks for the inputs that were missing (`flake-check-live.log`: no copy, no warning).

## Files to touch

| File | Change |
| --- | --- |
| `~/.omni-nix/core/default.nix` | `trusted-public-keys`: the nix-community key → the one the cache publishes; a comment above says where the key has to come from and what a wrong one does |

## Steps

#### T1. Replace the key in `core/default.nix`
- [x] edit — 2026-12-04: the key line and a comment above the list; nothing else in the file (committed in
      `95368ff` as 4 added / 1 removed). The review's one nit reworded the comment to name the real cost of a
      wrong key (the cache is never used): 4 lines now, 3 added / 2 removed, committed in `9caaee9`. Untouched,
      before and after alike: the generated `nix.conf` lists the cache.nixos.org key twice — a harmless
      duplicate list entry.
#### T2. Gates: `git add` the file, `nix flake check`, toplevel build into `/tmp/opencode/nix-community-key/result`
- [x] gates — 2026-12-04: `nix flake check` exit 0, 0 "ignoring substitute" lines, "all checks passed!"
      (flake-check.log); toplevel build exit 0 →
      `/nix/store/y2k8r3q6g4ws0kyxj9af33dh63lci2rv-nixos-system-nixos-btw-26.11.20261129.113c616`
      (`/tmp/opencode/nix-community-key/result`, build.log). That build still printed 3 warnings (base16,
      flake-utils, systems): it ran under the RUNNING system's `/etc/nix/nix.conf`, which keeps the old key
      until `omni-apply`. Closure diff vs `/run/current-system`: 6 store paths added / 6 removed, all system
      plumbing (`etc`, `nix.conf`, `system-units`, `unit-nix-daemon.service`, its restart trigger, the
      toplevel) — no package changes. The daemon restarts on switch: `nix-daemon.nix` in nixpkgs 26.11 sets
      `restartTriggers = [ config.environment.etc."nix/nix.conf".source ]`, and the trigger is among the 6.
      Re-run after the comment reword: `nix flake check` exit 0 again (`flake-check-2.log`), the rebuild
      exited 0 (`build-2.log`) and the rebuilt closure is identical to the one before the reword (`built.txt`
      vs `built-2.txt`: 2459 paths each, 0 differing, toplevel `y2k8r3q6…` in both) — a comment does not
      change the built system.
#### T3. Reviewer on the diff
- [x] reviewer — 2026-12-04: no blocker, no should-fix, one nit (the comment's "breaks nothing visibly" hid
      the cost: the cache is never used, so paths get built or fetched instead) → applied, see T1. Everything
      else confirmed against the evidence files: key value, built `nix.conf`, closure diff 6 / 6, scope (no
      other stale key in the repo), and replace-instead-of-append is safe because the old key never validated
      anything.
#### T4. The user applies; N3
- [x] `omni-apply` + N3 — 2026-12-04 08:40, N3 passes (evidence there)

## After the plan (user)

- [x] `omni-apply` — 2026-12-04 08:40
- [x] Commit the key fix in `~/.omni-nix` — `95368ff Fix warnings` (it also took the first version of this
      section)
- [x] Commit the comment reword — `9caaee9 Updated` (it also took the ledger as it stood then)
- [ ] Commit the closing ledger lines (this edit)
- Rollback: `sudo nixos-rebuild switch --rollback` (or put the old key back — that only brings the warnings
  back; nothing is built from it).

---

# PLAN — Starship: hostname label only over ssh (reversal of the always-on label)

Status: **built (2026-12-04); `omni-apply` and the commits stay with the user** — a separate plan appended
below the nix-community one, which stays as it is.
Date: 2026-12-04
Session scope: one flag + two comments in `modules/apps/essentials.nix`, plus the laptop's stock
`starship.toml` (outside this flake, edited over ssh with a backup); gates + evidence.

## Goal

Local shell on `nixos-btw`: no hostname label — at your own desk you know where you are. Shell over ssh
(either direction, e.g. `ssh nikos@10.0.0.59`): the prompt names the machine the session runs on.

## Background (2026-12-04)

User, verbatim: "startship config is oposite of what I need when i am on NixOS i know where i am i do not
need to see it like we have it now 🌐 nixos-btw .omni-nix main ❯ - i want to know the host that I am when i
ssh for example to ssh nikos@10.0.0.59"; then "you can use nikos / manolis1 = ssh nikos@10.0.0.59"
(ssh access to the laptop; the password itself is not written down anywhere in this repo).

- The always-on label is the Option B change of the first starship plan (`ssh_only = false`, literal `🌐`
  inside the module format) in `modules/apps/essentials.nix`.
- Starship skips the whole hostname module when `ssh_only = true` and none of `SSH_CONNECTION` /
  `SSH_CLIENT` / `SSH_TTY` is set: the module format (globe included) is not drawn and `$hostname` in the
  top-level format expands to nothing, so the prompt starts at `$directory`. This is the pre-Option-B
  behaviour the first plan's background recorded (`~ ❯` locally, `🌐 nixos-btw ~ ❯` over ssh).
- The laptop (10.0.0.59, hostname `omarchy`, Omarchy/Arch — not managed by this flake) still runs the
  stock `~/.config/starship.toml`: no `$hostname` in the top-level format and no `[hostname]` section, so
  it shows no name even when ssh'd into. The commands offered in the first plan were never run — verified
  over ssh 2026-12-04 (file matches upstream Omarchy byte for byte).

## Acceptance criteria

- [x] A1 The BUILT `starship.toml` has `ssh_only = true`; `starship prompt` from it without ssh variables
      → no label (starts with the directory); with `SSH_CONNECTION` set → `🌐 nixos-btw …`.
      — 2026-12-04: the closure's `/nix/store/440ibagqhf8qqc4if0xkp155si2yd3ls-starship-config`, line 36
      `ssh_only = true`; renders: without ssh variables → `.omni-nix main  ❯` (label count 0), with
      `SSH_CONNECTION` → `🌐 nixos-btw .omni-nix main  ❯` (label count 1).
- [x] A2 Laptop `~/.config/starship.toml` (backup kept): `$hostname` leads the top-level format and a
      `[hostname]` section with `ssh_only = true` renders `🌐 omarchy …` over ssh, plain locally on the
      laptop.
      — 2026-12-04, over ssh: backup `starship.toml.bak.1796469188`; line 3 leads with `$hostname`;
      `[hostname]` at lines 34-37. Renders in a scratch git repo: no ssh variables → `tmp.<dir> master ❯`;
      `SSH_CONNECTION` → `🌐 omarchy tmp.<dir> master ❯` (exactly one `omarchy`).
- [x] A3 Gates: `nix flake check` + toplevel build (no sudo) exit 0.
      — 2026-12-04: both exit 0 (U3).
- [ ] A4 (user, eyes) After `omni-apply`: a real local terminal on `nixos-btw` shows no label; an ssh
      session into either machine shows it.

## Files to touch

| File | Change |
| --- | --- |
| `~/.omni-nix/modules/apps/essentials.nix` | hostname module: `ssh_only = false` → `true`; rewrite its comment and the top-level `format` comment for the reversed choice |
| `10.0.0.59:~/.config/starship.toml` (outside this repo) | backup first; prepend `$hostname` to the top-level format; append `[hostname]` (`ssh_only = true`, literal-globe format, `bold yellow`) |

## Steps

#### U1. Repo edit in `modules/apps/essentials.nix`
- [x] edit — 2026-12-04: `ssh_only = false` → `true` (one line) and the two comments that had described
      the reversed choice (top-level `format` comment, hostname-module comment). Nothing else in the file;
      staged (`diff.txt` in the evidence dir).
#### U2. Laptop edit over ssh: backup, format line, section, render proof both ways
- [x] laptop — 2026-12-04: backup first (`~/.config/starship.toml.bak.1796469188`), then line 3 →
      `format = "$hostname[$directory$git_branch$git_status]($style)$character"` and `[hostname]`
      appended (`ssh_only = true`, literal-globe format, `bold yellow`). One self-inflicted bug, caught by
      the render proof: the first `sed` pattern `^format = "\[` also matched git_branch's format and
      prefixed `$hostname` there (line 16) — restored to `[$branch]($style) `. Final grep: `$hostname`
      appears only on line 3 and inside `[hostname]`.
#### U3. Gates: `git add` the file, `nix flake check`, toplevel build into `/tmp/opencode/starship-ssh-only/result`, render both ways
- [x] gates — 2026-12-04: `nix flake check` exit 0, 0 warnings, `all checks passed!` (flake-check.log);
      toplevel build exit 0 →
      `/nix/store/b69vbk2q7pld1kpq260622zqfqv5dvxc-nixos-system-nixos-btw-26.11.20261129.113c616`
      (build.log; only warning: `Git tree … is dirty`). First render attempt was void (`find` located no
      `starship.toml` under `result`, so `STARSHIP_CONFIG=""` fell back to starship's built-in default
      prompt) — redone against the config actually in the build's closure,
      `/nix/store/440ibagqhf8qqc4if0xkp155si2yd3ls-starship-config`: without ssh variables →
      `.omni-nix main  ❯` (label count 0); with `SSH_CONNECTION` → `🌐 nixos-btw .omni-nix main  ❯`
      (label count 1).
#### U4. Reviewer on the diff
- [ ] reviewer — BLOCKED 2026-12-04: the reviewer subagent failed with the account limit exhausted
      (\"Weekly/Monthly Limit Exhausted. Your limit will reset at 2026-12-06 03:00:26\"). Launch it after
      that time; the diff, evidence and renders above are unchanged.
#### U5. The user applies; A4
- [ ] `omni-apply` + real terminal

## After the plan (user)

- [ ] `omni-apply`
- [ ] Commit in `~/.omni-nix`
- Rollback: `sudo nixos-rebuild switch --rollback`; on the laptop restore `~/.config/starship.toml.bak.<timestamp>`.

---

# PLAN — mddog v1.6.0 → v1.11.0 (repo side only)

Status: **built, reviewed and live (2026-12-05); the commit stays with the user** — done in the
2026-12-05 build session; W6 happened with the user's switch of 15:45 (generation 71).

Date: 2026-12-05
Session scope: only this section. The other request of that session (web apps missing from the SUPER+Space
launcher) was fixed outside the repo, in `~/.local/share/applications/`, and is not part of this plan.

## Goal

Take the mddog pin from v1.6.0 to v1.11.0 through the flake with the test gate still on, so that
`omni-apply` upgrades `mdd` to 1.11.0. No hand-copied release binary.

## Background (2026-12-05)

- Installed: `mdd 1.6.0` (`/etc/profiles/per-user/nikos/bin/mdd`). Pin: `flake.nix:79`,
  `github:qu8n/mddog/v1.6.0`. Latest upstream release: v1.11.0 (published 2026-12-05), already reported
  as an UPDATE BY HAND row by the SOFTWARE bar popup (`~/.local/state/artcraft/status.json`).
- Upstream's own flake changed between the two tags in ONE hunk: the four macOS `checkFlags` skips
  became `doCheck = false;`. Left alone, the overrides in `modules/apps/mddog.nix` would sit on a
  package whose tests never run.
- User decisions (2026-12-05): "Do the repo side now" (this section; the user only runs `omni-apply`
  and commits) and "Keep tests" (`doCheck = true`, same gate as the v1.6.0 bump: 548 passed). A NEW test
  that fails for a NixOS-only reason gets a documented `--skip=<name>`; any other failure → stop.

## Acceptance criteria

- [x] A1 `flake.nix` pins `github:qu8n/mddog/v1.11.0`; the `flake.lock` diff touches only the `mddog`
      node (plus `nixpkgs-26_05-darwin` if upstream's lock moved).
      — 2026-12-05: `nix flake lock` exit 0; staged lock diff = 4 changed lines, all inside the `mddog`
      node (`lastModified`, `narHash`, `rev 613da6d3… → 4e5a447f81425de8c82327dee9d77c823e76bd58`,
      `ref v1.6.0 → v1.11.0`); `nixpkgs-26_05-darwin` untouched (`lock.diff`).
- [x] A2 `nix flake check` prints `all checks passed!`.
      — 2026-12-05: exit 0, `all checks passed!`, 1 warning (`Git tree … is dirty`, expected), 0 errors
      (`flake-check.log`).
- [x] A3 The toplevel build succeeds with mddog's `cargo test` run inside it: every `test result:` line
      reports 0 failed, and the mddog store path in the build is `mddog-1.11.0`.
      — 2026-12-05: `build exit=0`; 13 `test result:` lines, all `0 failed` (633 passed, 1 filtered by the
      documented skip); `result/etc/profiles/per-user/nikos/bin/mdd` resolves to
      `/nix/store/kds08zzmhhimv6rfjsnhhff8vvc109qi-mddog-1.11.0/bin/mdd`, which prints `mdd 1.11.0`
      (`build.log`). No new skip was needed.
- [x] A4 (user, eyes) after `omni-apply`: `mdd --version` prints `mdd 1.11.0`.
      — 2026-12-05: applied by the user's switch of 15:45 (generation 71, started from the popup's PhotoCraft
      upgrade, not a typed `omni-apply`); `mdd --version` on the live system → `mdd 1.11.0`.

## Files to touch

| File | Change |
| --- | --- |
| `flake.nix` | mddog input tag `v1.6.0` → `v1.11.0`; its comment now says three test overrides |
| `flake.lock` | regenerated by `nix flake lock` (mddog node only) |
| `modules/apps/mddog.nix` | `doCheck = true;` + the reason (upstream sets `doCheck = false` since v1.11.0) |

## Steps

#### W1. Edits: this section, the tag, `doCheck = true`
- [x] edit — 2026-12-05: `flake.nix` tag `v1.6.0` → `v1.11.0` + comment count "two" → "three test
      overrides"; `modules/apps/mddog.nix` `doCheck = true` + the v1.11.0 note (and the tense of the
      "runs `cargo test`" sentence). Nothing else (`diff.txt`).
#### W2. Relock
- [x] relock — 2026-12-05: `git add flake.nix modules/apps/mddog.nix PLAN.md` → `nix flake lock` →
      `git add flake.lock` → `git diff --cached flake.lock`
      - verify: lock diff touches only `mddog` (+ `nixpkgs-26_05-darwin`).
      - passed — exit 0 (`relock.log`); the diff is the 4 `mddog` lines only (`lock.diff`).
#### W3. Gate: `nix flake check`
- [x] flake check — 2026-12-05: `nix flake check` (log: `/tmp/opencode/mddog-v1.11.0/flake-check.log`)
      - verify: exit 0, `all checks passed!`.
      - passed — exit 0, `all checks passed!`, only the `Git tree … is dirty` warning.
#### W4. Toplevel build into `/tmp/opencode/mddog-v1.11.0/result`
- [x] build — 2026-12-05: `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o
      /tmp/opencode/mddog-v1.11.0/result` (`build.log`)
      - verify: exit 0; `mddog-1.11.0` store path; every `test result:` line 0 failed.
      - passed — `build exit=0`; 13 `test result:` lines = 633 passed / 0 failed / 1 filtered out, no
        `FAILED`/`panicked` line; mddog store path `kds08zzmhhimv6rfjsnhhff8vvc109qi-mddog-1.11.0`; result
        `y53m3mdps5xnl7s943g0bl5mim4j0q39-nixos-system-nixos-btw-26.11.20261129.113c616`.
#### W5. Reviewer on the diff
- [x] reviewer — 2026-12-05: `reviewer` subagent on `git diff --cached` (one review for both sections).
      - passed — VERDICT approve; no findings on the pin, the lock or the `doCheck` override. One nit: the
        procps comment's delete condition was stale (upstream sets `doCheck = false`, so it will not "add
        procps to its own check inputs" by itself); reworded, then both gates re-run on the final tree:
        `all checks passed!`, `build exit=0`, 0 derivations rebuilt, identical result `6ygq8pb9…`
        (`/tmp/opencode/webapp-unhide/flake-check-2.log`, `build-2.log`).
#### W6. The user applies; A4
- [x] apply — 2026-12-05: the user's switch of 15:45 (generation 71) + `mdd --version` → `mdd 1.11.0`.

## After the plan (user)

- [x] `omni-apply` — 2026-12-05: done by the user's switch of 15:45 (generation 71), started from the
      popup's PhotoCraft upgrade.
- [ ] Commit in `~/.omni-nix`
- Rollback: `sudo nixos-rebuild switch --rollback`, or set the tag back to `v1.6.0`, relock and apply.

---

# PLAN — Chromium web apps: automatic un-hide for the launcher

Status: **built and reviewed (2026-12-05); `omni-apply` and the commits stay with the user** — done in
the 2026-12-05 build session right after the mddog section above; L5 is the user's. The timer is NOT
in the live system yet (generation 71 predates it), so it needs its own `omni-apply`.

Date: 2026-12-05
Session scope: only this section. It was meant to ride on the same `omni-apply` as the mddog bump above;
that switch happened at 15:45, before this section was staged, so the timer needs its own `omni-apply`.

## Goal

Web apps installed from Chromium (draw.io, YouTube, …), today's and future ones, are listed by the
SUPER+Space launcher without a hand edit.

## Background (2026-12-05)

- Root cause (verified): Chromium registers some web apps with `NoDisplay=true` in
  `~/.local/share/applications/chrome-<app id>-<profile>.desktop`, and Quickshell 0.3.2 leaves NoDisplay
  entries out of `DesktopEntries.applications`, so the bar never sees them (probe: 37 entries before the
  edit, 40 after). The launcher rebuilds its list by itself when a file there is replaced.
- One-time fix already applied by hand on 2026-12-05 (backups in
  `/tmp/opencode/webapp-launcher-fix/backup/`): YouTube, draw.io and Claude are listed again.
- Chromium keeps an entry visible once the line is gone (`web_app_shortcut_linux.cc` reads the existing
  file; the visible install path replayed with exit 0 in a sandbox copy). Why it hides some installs is
  unknown (flathub/org.chromium.Chromium#301), so this plan treats the symptom on purpose.
- User decisions (2026-12-05): "Auto un-hide" (a user timer; not the declarative `WebAppInstallForceList`
  policy, whose launcher visibility is unverified) and "Append plan, build now".

## Acceptance criteria

- [x] L1 `home/chromium.nix` declares the user service `chromium-webapp-unhide` (oneshot) and its timer
      (`OnStartupSec`/`OnUnitActiveSec` = 30 s, `WantedBy = timers.target`).
      — 2026-12-05: built units in the result's `home-manager-files`: `chromium-webapp-unhide.service`
      (`Type=oneshot`, `ExecStart=…/chromium-webapp-unhide/bin/chromium-webapp-unhide`) and
      `chromium-webapp-unhide.timer` (`OnStartupSec=30s`, `OnUnitActiveSec=30s`,
      `WantedBy=timers.target`), same layout as the live `artcraft-check.timer`.
- [x] L2 The script rewrites only `chrome-<32 chars>-<profile>.desktop` files that contain the exact line
      `NoDisplay=true`, and never a file written in the last 5 seconds.
      — 2026-12-05: fixture matrix on the built script, 19 PASS / 0 FAIL (`/tmp/opencode/webapp-unhide/matrix.log`).
- [x] L3 `nix flake check` passes and the toplevel build succeeds; the result contains both units and the
      `timers.target.wants/chromium-webapp-unhide.timer` symlink.
      — 2026-12-05: `all checks passed!` (exit 0) and `build exit=0`; result
      `6ygq8pb9g15958yxpc52vzc01r8hhxip-nixos-system-nixos-btw-26.11.20261129.113c616`; its closure holds
      the service `9j2h2jqj…`, the timer `4n4h6w8m…`, the `timers.target.wants` symlink to that timer and
      the script `m0fx5kb3…` (`/tmp/opencode/webapp-unhide/closure-grep.txt`).
- [x] L4 The script built by the flake passes the fixture matrix outside systemd and as a transient unit
      under the real user manager, and is a no-op on the current `~/.local/share/applications`.
      — 2026-12-05: same matrix run as L2 (`matrix.log`): 19 PASS / 0 FAIL, including the transient unit
      `chromium-webapp-unhide-t2` under the real user manager (no output, exit 0, every real file
      byte-identical).
- [ ] L5 (user, eyes) after `omni-apply`: `systemctl --user list-timers` lists `chromium-webapp-unhide.timer`;
      a web app installed from Chromium is listed by SUPER+Space within about a minute.

## Files to touch

| File | Change |
| --- | --- |
| `home/chromium.nix` | un-hide script (`writeShellApplication`), user service, timer; header note |
| `PLAN.md` | this section |

## Steps

#### L1. Script and units in `home/chromium.nix`
- [x] edit — 2026-12-05: `chromium-webapp-unhide` script, service, timer, header note
      - verify: the script derivation builds, which runs shellcheck (`writeShellApplication` check phase).
      - passed — script derivation built, exit 0 (`script-build.log`; ShellCheck 0.11.0 is a build input);
        shellcheck 0.11.0 run directly on the built script: exit 0, `bash -n`: exit 0; output
        `m0fx5kb3gjylb4abag17mxb57d7pans0-chromium-webapp-unhide`; the glob in it has 32 `?`.
#### L2. Fixture matrix on the built script
- [x] fixtures — 2026-12-05: the script's store path (`nix build <script drv>^out`; `nix eval` cannot
      coerce HM's `ExecStart` list), run on fixtures in `/tmp/opencode/webapp-unhide/`
      - verify: hidden 32-char fixture unhidden (diff = the one line); untouched: a file without the line,
        31- and 34-char ids, a non-Chromium hidden entry, a file younger than 5 s (unhidden by the next run),
        and the real directory (sha256 of every file unchanged, exit 0); the same inside a transient user
        unit.
      - passed — `matrix.sh` exit 0, 19 PASS / 0 FAIL (`matrix.log`): run 1 unhid exactly the 32-char
        fixture and the draw.io backup copy; a 31-char id, a 34-char id and `claude-code-url-handler.desktop`
        untouched; the too-fresh file was left alone and unhidden by run 2; empty and missing directory:
        exit 0, no output; the real directory and the transient unit `chromium-webapp-unhide-t2`
        (user-manager environment): no output, exit 0, every real file byte-identical; `-t1` with `HOME`
        at the fixtures used the `~/.local/share` fallback.
#### L3. Gates: `git add`, `nix flake check`, toplevel build
- [x] gates — 2026-12-05: `git add home/chromium.nix PLAN.md` → `nix flake check` → `nix build
      .#nixosConfigurations.nixos-btw.config.system.build.toplevel -L -o /tmp/opencode/webapp-unhide/result`
      - verify: `all checks passed!`; build exit 0; units + wants symlink in the result.
      - passed — `all checks passed!` (exit 0, `flake-check.log`); `build exit=0`, 10 derivations built
        (`build.log`); both units and `timers.target.wants/chromium-webapp-unhide.timer` in the result
        (`closure-grep.txt`). Re-run after the reviewer's nit: 0 derivations built, identical result
        (`flake-check-2.log`, `build-2.log`).
#### L4. Reviewer on the diff
- [x] reviewer — 2026-12-05: `reviewer` subagent on `git diff --cached` (one review for both sections).
      - passed — VERDICT approve; no findings on the script logic, its blast radius, the units (checked
        against the locked Home Manager `systemd.nix`) or the Nix escaping; the one nit was in
        `modules/apps/mddog.nix` (see W5).
#### L5. The user applies; L5
- [ ] `omni-apply` + `systemctl --user list-timers`

## After the plan (user)

- [ ] `omni-apply` — for the timer; the mddog bump above is already live (switch of 15:45)
- [ ] Commit in `~/.omni-nix`
- Rollback: `sudo nixos-rebuild switch --rollback`. Files the script already unhid stay unhidden, which
  is harmless.
