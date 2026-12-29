# Plan archive — `omni-nix`

Finished plans, moved here **verbatim** from `PLAN.md` — the first six on 2026-12-05, the two
`llm-gateway` plans on 2026-12-23, the skills-pipeline plan on 2026-12-29 — so the live ledger stays
short. Nothing below the rule is edited any more. `PLAN.md` keeps the open boxes of these plans under
"Open items carried over" and links back here for the evidence.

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

---

# PLAN — OpenCode → the local `llm-gateway`: provider `gateway` (`nixos-btw`)

Status: **built, applied and verified** (2026-12-21; committed as `b96e616`, `omni-apply` run by the user on
2026-12-22) — provider `gateway` in the flake module, models `smart` + `local-qwen`, reviewed with no blocking
finding; A1–A8 hold. A8 was closed on 2026-12-23 by the builder at the user's request, as a CLI probe against a
temporary gateway instance; the eyes-only rest of "After the plan" is under "Open items carried over". The section
moved to `docs/plan-archive.md` on 2026-12-23.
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
- [x] A8 (after `omni-apply`, user) `opencode models` lists `gateway/*`, and a prompt on `gateway/smart` is answered
  through the gateway.
  — 2026-12-23: `opencode models` lists the `gateway/*` rows (five: phase 2 added three) and
  `echo "${GATEWAY_KEY:+set}"` prints `set`, both in a new interactive bash. No gateway was running, so the builder
  started a temporary one (the transient user unit `llm-gateway-check`, the live `config.toml`, stopped after) and
  sent the prompt from OpenCode 2.6.6 in a scratch env: `gateway/smart` answered `ok`, exit 0, 13 s. The gateway
  logged `provider=zai upstream_model=glm-5.4 status=200 streamed=true fallbacks=1` after
  `WARN strata unreachable … trying next target` — Strata is not running today, so the first hop fell through to
  Z.ai. The tool run is phase 2's A7.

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
  — 2026-12-23: verified since — phase 2's steps 3 and 5 (2026-12-22), and again on 2026-12-23: A8 and phase 2's
  A7.
- **`smart` can reach cloud providers** (Z.ai, OpenRouter) when the local hop fails. Fine on this machine;
  `local-only` projects must not allow `gateway`, and they already do not.
- **`GATEWAY_KEY` is exported to every process started from an interactive bash shell**, like the other two keys.
- A velocity-side failure in the gate is not from this plan.

## After the plan (user)
- [x] Gateway side (in `~/github/ngeran/llm-gateway`, its own repo): `config.toml` → listen on port 8090 —
  `127.0.0.1:8090` is all OpenCode needs; `0.0.0.0:8090`, the `config.example.toml` default, also serves the LAN
  (a proxy that forwards to cloud providers, open behind the visitor passes alone) — your call; the Strata entries
  from `:8000` to `127.0.0.1:8080` (`config.example.toml` has them), model id `qwen4-35b-a3b-ud-q4_k_xl`;
  `./target/debug/llm-gateway new-key` and put the printed `hash = "…"` line in place of the `opencode` entry's
  `PASTE_HASH_HERE`; start the gateway (master key and admin token per its README).
  — 2026-12-23: the `config.toml` and the hash were done by the plan below's steps 1–2 (2026-12-22) and seen in
  the live `config.toml` today: `listen = "127.0.0.1:8090"`, Strata on `127.0.0.1:8080` (both doors), model id
  `qwen4-35b-a3b-ud-q4_k_xl`, the `opencode` entry's hash in place. No master key: the plan below keeps the keys in
  the environment (the vault is off). The gateway ran today only as a temporary instance — "start it and leave it
  open" is the first open box of the plan below.
- [x] Save the pass once, mode 600, without it touching shell history:
  `(umask 077; cat > ~/.config/secrets/llm_gateway_key)`, paste it, Enter, Ctrl-D (the export line strips
  newlines). Never into a tracked file or a chat.
  — 2026-12-23: the file is there — mode 600, 68 bytes, rotated with the other keys on 2026-12-22 — and its sha256
  equals the `opencode` entry's hash in the gateway's `config.toml` (compared by the builder; neither printed).
- [x] `omni-apply`.
  — 2026-12-23: run by the user on 2026-12-22, before phase 2's build — the live system carries the provider.
- [ ] Open a new shell (the export lives in `programs.bash.initExtra`): `echo "${GATEWAY_KEY:+set}"` → `set`
  (an empty key file exports an empty value, and an empty value prints nothing — same as the two existing key
  exports); `opencode models | grep '^gateway/'` → two lines; pick `gateway/smart` with `/models`, send a prompt,
  run a tool.
  — 2026-12-23: the first two hold in a new interactive bash — `set`, and five `gateway/` lines (phase 2 added
  three). The prompt and the tool ran in the CLI form instead of the TUI (A8, phase 2's A7); the `/models` pick is
  eyes-only and stays open under "Open items carried over".
- [ ] Rollback if wanted: `sudo nixos-rebuild switch --rollback` (provider, export, docs).
  — 2026-12-23: not wanted — the switch stayed. An instruction, not an open item.
- [x] Commit this plan's files.
  — 2026-12-23: `b96e616 LLM GATEWAY` (2026-12-21 20:23).
- [x] Move this section to `docs/plan-archive.md` when done.
  — 2026-12-22: the first two boxes (the gateway's `config.toml`, the pass) are taken over by the plan below — its
  steps 1–2 do them and step 3 proves the wire. `omni-apply`, the new-shell check, the rollback, the commit and the
  archive stay here; A8 is read as covering `gateway-anthropic/glm-5.4` too.
  — 2026-12-23: moved verbatim, together with the plan below; the open boxes are under "Open items carried over".

---

# PLAN — OpenCode → the local `llm-gateway`, phase 2: Z.ai, Nemotron, DeepSeek V4.1 (`nixos-btw`)

Status: **built, applied and verified** (2026-12-22; committed as `df6d22c`, `omni-apply` run by the user — the
live system is the latest build) — A1–A7 hold; A7 was closed on 2026-12-23 by the builder at the user's request,
with CLI probes against a temporary gateway instance that was stopped after (the long-running gateway stays the
user's). The ledger's closing lines and the reviewer's two doc fixes are committed (`8dce491`). **Secrets rotated
and verified on 2026-12-22 — see the dated note under A2.** The section moved to `docs/plan-archive.md` on
2026-12-23; its open boxes are under "Open items carried over".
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
  — 2026-12-22, later: **rotated and verified.** The user wrote new `zai_key` (50 bytes), `nvidia_key` (71) and
  the gateway pass (68) in their own terminal and replaced the `opencode` key's hash in `config.toml` (line 159;
  no other line changed). Verified read-only, no value printed: sha256 of the pass file (newlines stripped, as the
  bashrc export does) equals that hash; through a temporary instance on 18090 (`rotate-verify.sh`,
  `rotate-verify2.sh`) both `/v1/models` lists came back, `glm-5.3-flash` (Z.ai, Anthropic door) and all three
  Nemotron rows answered `ok` (lightning spends ~250 reasoning tokens before its text), `/admin/providers` = `env`
  for nvidia, zai, zai_anthropic; Z.ai's OpenAI-style door answered 200 to a model list with the new key (13 glm
  ids). The instance was stopped by its pid. Earlier attempts had found the pass file still holding the old pass
  and `zai_key` empty (0 bytes) — caught before any gateway ran with them. Still the user's: revoke the old keys
  at the consoles; start the gateway and OpenCode from a new shell (shells opened before the rotation hold the
  old keys); delete this session's transcript and the `.out` file.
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
- [x] A7 (after `omni-apply`, user) phase 1's A8 plus `gateway-anthropic/glm-5.4`: listed, a prompt answered, a tool
  run.
  — 2026-12-22, after `omni-apply` (live = the latest build, `vvhkhb2yrqm…`): listed — `opencode models` prints all
  seven rows; `GATEWAY_KEY` is set in a new interactive bash. The prompt and the tool wait for the gateway to be
  started: nothing listens on 8090.
  — 2026-12-23: all three hold, from OpenCode 2.6.6 in a scratch env against a temporary instance of the gateway
  (the transient user unit `llm-gateway-check`, the live `config.toml`, stopped after): `gateway/smart` and
  `gateway-anthropic/glm-5.4` each answered a prompt (`ok`, 13 s and 2 s) and ran a tool (`read` on a `probe.txt`
  holding a random token; the answer was the token). Gateway log: `smart` → `provider=zai upstream_model=glm-5.4
  status=200 streamed=true fallbacks=1` after `WARN strata unreachable … trying next target` (Strata is not
  running today); `glm-5.4` → `provider=zai_anthropic upstream_model=glm-5.4 … fallbacks=0`. Six requests in
  `/admin/activity`, each `status=200` without an error, and none of the `connection closed before the answer
  finished` lines seen on 2026-12-22. The `/models` pick inside the TUI and the dashboard view are the eyes boxes
  below.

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
  — 2026-12-23: still open — nothing starts the gateway by default, and the builder leaves none running. Both
  binaries served the live `config.toml` today: the debug one in A7's probes, `./target/release/llm-gateway`
  (built today) in a smoke test. Strata was not running, so `smart` was answered by Z.ai `glm-5.4`. With the
  gateway down the `gateway*` models stay listed, and a prompt on one of them retries for about 80–100 s before it
  fails with `ECONNREFUSED`. Carried to "Open items carried over".
- [ ] Dashboard `http://127.0.0.1:8090/dashboard`, token = `cat ~/.config/secrets/llm_gateway_admin_token`:
  Providers tab, `zai` shows `env`.
  — 2026-12-23: the API said `env` for `zai`, `zai_anthropic` and `nvidia`, `none` for the other four (OpenRouter
  has no key) — `/admin/providers`. The page itself is eyes-only — carried.
- [ ] A7: `/models` → `gateway/smart`, a prompt and a tool; `gateway-anthropic/glm-5.4`, a prompt and a tool; both
  show up in the dashboard.
  — 2026-12-23: done in its CLI form — see A7's dated line. The `/models` pick inside the TUI and the dashboard
  view are eyes-only — carried.
- [ ] (not applicable — Q3 was skipped on 2026-12-22; left for a later DeepSeek plan) With Q3: a key and credit at
  platform.deepseek.com, `(umask 077; cat > ~/.config/secrets/deepseek_key)`,
  paste, Enter, Ctrl-D; a new shell; restart the gateway (it reads its environment at startup).
  — 2026-12-23: not an open item — see the parenthetical.
- [ ] Rollback if wanted: `sudo nixos-rebuild switch --rollback` (both phases' Nix); the gateway config from
  `/tmp/opencode/gw-plan/config.toml.orig`.
  — 2026-12-23: not wanted — the switch stayed. An instruction, not an open item.
- [x] Commit this plan's files.
  — 2026-12-22: `df6d22c LLM Gateway` holds the build (module, docs, ledger as of step 6). Staged on top of it,
  uncommitted: this ledger's closing lines and the reviewer's two doc fixes (`PLAN.md`,
  `configs/opencode/CONFIGURATION.md`) — the system was applied from that index, so the live docs already have
  them.
  — 2026-12-23: the rest followed — `8dce491 OpenCode` (2026-12-22 17:57) holds the closing lines and the doc
  fixes; the rotation note under A2 and today's closing lines are staged for the commit that moves this section
  to the archive. `flake.nix` and `flake.lock`, staged in the same index by someone else, stay out of it.
- [x] Move both gateway sections to `docs/plan-archive.md` when A7 (and phase 1's A8) is ticked.
  — 2026-12-23: both moved verbatim, phase 1 first; the open boxes are under "Open items carried over".

---

# PLAN — the new skills in the pipeline: plan seams, `PLAN.md` as the spec, third-party skills on record (`nixos-btw`)

Status: **built, applied and verified** (2026-12-29; committed as `074e2e7`, `omni-apply` run by the
user — the live system is the build the gate proved; moved to the archive the same day). Drafted at
the owner's request after the `mattpocock/skills` install, in the session that did the install;
built the same day in the session that wrote it, on the owner's approval (steps 1–6). Gates 2–5
passed on the staged tree, twice — the second time after the review (no blockers; one should-fix
applied: the `AGENTS.md` bullet now starts with a verb; two nits — one verified in the velocity
plugin, one no change).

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

- [x] `omni-apply`, then: `rg -c 'test seam' ~/.config/opencode/prompts/plan.txt` → `1`;
  `rg -c '^- ' ~/.config/opencode/AGENTS.md` → `17`; `rg -c -i 'third-party skills'` on
  `~/.config/opencode/CONFIGURATION.md` and `~/.opencode/CONFIGURATION.md` → `2` each.
  — 2026-12-29: applied by the user; the builder re-ran the three checks read-only — `1`, `17`, and `2` on
  each `CONFIGURATION.md` copy; `/run/current-system` is the gated build (`/tmp/opencode/skills-plan/result2`)
  and all four deployed paths are store symlinks.
- [ ] Next planning session: the plan carries a seam per behaviour-changing step and a build that loads
  `tdd` does not stop to ask (A1, A2 live).
- [x] Commit this plan's files by path (the four files and `PLAN.md`); move this section to
  `docs/plan-archive.md` when done.
  — 2026-12-29: the four files and the ledger lines are in `074e2e7 OpenCode`; the section moved verbatim the
  same day, and the open Eyes box above is under "Open items carried over". This move and that Eyes item are
  staged for their own commit.
