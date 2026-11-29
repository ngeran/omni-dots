# PLAN — NixOS 26.05 → 26.11 upgrade (`nixos-btw`)

Status: **applied and running (2026-11-29)** — the user ran `omni-apply` and rebooted;
`nixos-version` is 26.11.20261129.113c616 on kernel 6.18.65, no failed units.
Date: 2026-11-29
Session scope: move the inputs to 26.11, delete the driver override 26.11 makes redundant,
fix what the release notes break, prove the system builds. **No `switch`, no reboot** — the
user approves those.

## Goal

Upgrade the flake from `nixos-26.05` to `nixos-26.11` with unchanged behaviour, and list
every incompatibility found (fixed here, or flagged for the user).

## Acceptance criteria

- [x] `nixpkgs` is locked to a `nixos-26.11` commit; home-manager and stylix are locked to
      commits that evaluate against it — 2026-11-29: nixpkgs 113c61690ba6, home-manager master 5f5abf5eb8de, stylix master 3482216365d1
- [x] the `nixpkgs-nvidia` input and its lock node are gone; the driver still evaluates to
      620.73.04 (what runs today) — 2026-11-29: checked by eval (step 4)
- [x] `system.stateVersion` and `home.stateVersion` are still `"26.05"` — 2026-11-29: both evaluate to "26.05"
- [x] the dashboard's pkexec path keeps working under 26.11 (wrapper is opt-in there) — 2026-11-29: `enablePkexecWrapper` and `wrappers.pkexec.enable` are true; runtime check after the switch
- [x] `nix flake check` passes and the system toplevel builds without sudo — 2026-11-29: exit 0; built `nixos-system-nixos-btw-26.11.20261129.113c616`
- [x] `reviewer` subagent run on the staged diff; findings fixed — 2026-11-29: verdict "ship"; unused `lib` argument removed, Status line synced
- [x] incompatibility list delivered to the user — 2026-11-29: delivered with the final report

## Files to touch

| File | Change |
| --- | --- |
| `flake.nix` | inputs: nixpkgs → `nixos-26.11`, home-manager + stylix → `master`, delete the NVIDIA pin block |
| `flake.lock` | written by `nix flake lock` only |
| `modules/nvidiagpu-compute.nix` | plain `nvidiaPackages.stable`; override comments rewritten |
| `modules/stylix.nix` | `security.polkit.enablePkexecWrapper = true;` next to the polkit rule |
| `core/default.nix` | journald `SyncIntervalSec` via `services.journald.settings.Journal` (`extraConfig` is removed in 26.11) |
| `CLAUDE.md`, `README.md`, `home/default.nix`, `hosts/desktop/default.nix`, `modules/apps/video-editing.nix` | version mentions in comments/docs only |
| `modules/pwnagotchi.nix` | avahi `publish.enable` / `publish.addresses` → `settings.publish` |
| `modules/ollama.nix` | `services.ollama.models` → `modelsDir` |
| `home/apps.nix` | explicit `home.pointerCursor.enable`; Qt platform theme `gtk` → `gtk3` |

## Context

Facts verified on 2026-11-29 on this machine:

- Running system: generation 58, NixOS `26.05.20260911.21a67dc`, kernel 6.18.50, NVIDIA
  driver 620.73.04 (open kernel module, `DynamicPowerManagement 0`). Git tree clean at
  `03d56c0 LLM Setup`.
- `nixos-26.11` exists (first commit 2026-11-29 04:17 UTC). home-manager and stylix have
  **no `release-26.11` branch** ("Branch not found"); their `master` tips are 2026-11-27 and
  2026-11-28. Their release notes confirm master targets the new stable.
- `flake.lock`: the system nixpkgs is the node `nixpkgs_2`. `velocity` and `nixos-hardware`
  carry their own nixpkgs and do not follow the root, so they are not affected.
  (Pre-second-pass reading; both now follow — see Housekeeping.)
- velocity's modules take the host's `pkgs` (HM module = `import ./nix/hm-module.nix self`;
  NixOS module = one PAM service option). Its own nixpkgs only builds `velocity-plugin`.
- NixOS 26.11 release notes, items touching this config:
  - `pkexec` setuid wrapper is opt-in (`security.polkit.enablePkexecWrapper`) — this repo
    runs `pkexec qs-apply-wallpaper` from the dashboard (`modules/stylix.nix`).
  - `security.wrappers` sources must be ELF binaries — used by `modules/apps/netwatch.nix`
    and `modules/apps/sniffnet.nix` (both point at package binaries).
  - `programs.fuse` is opt-in (consumers enable it) — value in the new eval to be checked.
  - `services.journald.extraConfig` is removed (→ `services.journald.settings.Journal`) —
    `core/default.nix` sets `SyncIntervalSec=15s` there. Not in my notes reading: the first
    `nix flake check` failed on it (step 5b).
  - `programs.hyprland` enables `security.rtkit` by default — already on (`modules/audio.nix`).
  - Portals are found via `XDG_DATA_DIRS` — config uses `xdg.portal.extraPortals` (fine).
  - `qt.platformTheme` drops `gtk2` — config used `qt.platformTheme.name = "gtk"`;
    Home Manager now deprecates that name, so step 5c moved it to `"gtk3"` (same plugin).
  - Removed and not used here: `systemd.user.extraConfig`,
    `security.unprivilegedUsernsClone`, `lib.nixosSystem` `extraArgs`/`check`.
  - Informational: systemd-boot entries are renamed (old ones keep working as rollback);
    `networking.firewall.checkReversePath` defaults to `"loose"`; openssh adds an ML-DSA
    host key; Nix becomes 2.35 (2.34.8 here).
- Home Manager 26.11 notes: long-deprecated aliases are removed and now fail evaluation
  ("names the replacement"). A grep of `home/` and `modules/` finds none of the named
  options; the build proves the rest.
- The nvidia module's own TODO asks for exactly this: once the channel carries ≥ 620.73.04,
  delete the input and the override and restore `nvidiaPackages.stable`.

## Decision log

- 2026-11-29, user: "nixos 26.11 has been released , i was waiting a long time for this
  update , review the current configuration and make the changes needed to upgrade. Also
  flag any incomatibilities"

## Locked decisions

| Decision | Choice |
| --- | --- |
| nixpkgs | `nixpkgs/nixos-26.11` |
| home-manager, stylix | `master` until `release-26.11` exists; then switch the URLs (lock keeps the rev meanwhile) |
| state versions | keep `"26.05"` (system and home) |
| NVIDIA driver | channel's `nvidiaPackages.stable` (620.73.04 in 26.11); pin and override deleted |
| Unstable-sourced packages (Hyprland + portal, opencode, matugen, davinci) | unchanged this round — flagged as a follow-up |
| `switch`, reboot | not run by this session; the user approves |

## Conventions

- The flake reads the git index: `git add` before any check. Never `switch` without approval.
- Evaluation check without sudo:
  `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel`
  (never `nixos-rebuild switch`). Build links go to `/tmp/opencode/upgrade2611/`, not the repo.
- `git` always as `git -C ~/.omni-nix …`.
- Small modules, comments explain why, complete files. No new dependencies.
- Validate in order: `nix flake check`, then the real build. Fix failures before moving on.
- Run the `reviewer` subagent on `git -C ~/.omni-nix diff --cached` and fix what it finds.

## Steps

### Phase 0 — Baseline

#### 1. HEAD builds on 26.05 and matches the running system
- Tree untouched. Build:
  `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel -o /tmp/opencode/upgrade2611/baseline`
- Check: `readlink -f /tmp/opencode/upgrade2611/baseline` vs `readlink -f /run/current-system`
- [x] equal — both are
      `/nix/store/6zqcfj56c9yh737y4kkrzfmywbasc46g-nixos-system-nixos-btw-26.05.20260911.21a67dc`
      (2026-11-29; build was instant). HEAD is what runs: no never-applied change rides
      along with the upgrade.

### Phase 1 — Inputs

#### 2. `flake.nix` → 26.11
- `nixpkgs.url = "nixpkgs/nixos-26.11"`
- home-manager and stylix: `github:nix-community/<name>/master` (no release branch yet)
- delete the `nixpkgs-nvidia` input and its comment block; keep the sentences that explain
      why `nixpkgs-unstable` stays on its own lock (they still apply)
- nixvim comment: drop "for 26.05 compatibility"
- `git -C ~/.omni-nix add flake.nix && nix flake lock`
- Check: `git -C ~/.omni-nix diff flake.lock` — only the nixpkgs, home-manager and stylix
  nodes (plus their own inputs) change; no `nixpkgs-nvidia` node left
- [x] lock shows `nixos-26.11` for the system nixpkgs — passed 2026-11-29: `nixpkgs_2` → `nixos-26.11` rev `113c61690ba6`;
  home-manager → master `5f5abf5eb8de`; stylix → master `3482216365d1` (plus its own `gnome-shell` and nix-systems
  sub-inputs); `nixpkgs-nvidia` node gone; every other root input byte-identical.

#### 3. What the lock actually gives
- Check:
  `nix eval --raw .#nixosConfigurations.nixos-btw.config.hardware.nvidia.package.version`
  → 620.73.04
- Check: `nix eval --raw .#nixosConfigurations.nixos-btw.config.boot.kernelPackages.kernel.version`
- Check: `nix eval --raw .#nixosConfigurations.nixos-btw.pkgs.hyprland.version`
- [x] driver version equals today's; kernel and Hyprland versions recorded — 2026-11-29: `nvidiaPackages.stable`
  620.73.04 (same as running); kernel 6.18.65 (running 6.18.50); Hyprland 0.57.2 (same as the unstable override);
  xdg-desktop-portal-hyprland 1.5.0; Nix 2.35.6 (running 2.34.8); channel opencode 2.3.0.

### Phase 2 — Driver override

#### 4. `modules/nvidiagpu-compute.nix`: back to the channel driver
- `package = config.boot.kernelPackages.nvidiaPackages.stable;`
- comments: keep the Xid history and the kernelPackages-scoping lesson, say why the pin
      went away; drop the now unused `inputs` argument
- Check: `nix eval --raw .#nixosConfigurations.nixos-btw.config.hardware.nvidia.package.version`
  still prints 620.73.04;
  `grep -nE "inputs\.nixpkgs-nvidia|nixpkgs-nvidia\.url" flake.nix modules/nvidiagpu-compute.nix`
  prints nothing (the history comments keep the input's name)
- [x] both hold — 2026-11-29: eval prints 620.73.04; grep prints nothing

### Phase 3 — 26.11 incompatibilities

#### 5. pkexec wrapper (breaks without a change)
- Check: `nix eval --raw .#nixosConfigurations.nixos-btw.config.security.polkit.enablePkexecWrapper`
  (option exists, value before the fix)
- set `security.polkit.enablePkexecWrapper = true;` in `modules/stylix.nix` with a comment
- Check: same eval prints `true`
- [x] holds — 2026-11-29: `enablePkexecWrapper` is `true`; `security.wrappers.pkexec`
  evaluates to enable=true, setuid=true, owner root (was enable=false before the fix,
  enable=true on the 26.05 baseline)

#### 5b. Journald: `services.journald.extraConfig` is removed (found by `nix flake check`)
- Step 9's first run failed the evaluation: "The option definition
  `services.journald.extraConfig' … no longer has any effect; please remove it.
  Use services.journald.settings.Journal instead." — `core/default.nix` sets
  `SyncIntervalSec=15s` there (crash-evidence hardening).
- Replace it with `services.journald.settings.Journal.SyncIntervalSec = "15s";`
  (option verified in the locked nixpkgs: `nixos/modules/system/boot/systemd/journald.nix` —
  freeform `attrsOf unitOption`, rendered by `settingsToSections`)
- Check: `nix eval --json .#nixosConfigurations.nixos-btw.config.services.journald.settings.Journal`
  shows `SyncIntervalSec` `"15s"`; step 9 passes
- [x] holds — 2026-11-29: `services.journald.settings.Journal` evaluates to
  `{"Audit":"keep","SyncIntervalSec":"15s"}`; `core/default.nix` edited

#### 5c. Options the build reported as renamed, obsolete or deprecated
- Read the `evaluation warning:` lines of the build log (the first build had six).
- Fixed: avahi `publish.enable` and `publish.addresses` → `services.avahi.settings.publish`
  (modules/pwnagotchi.nix); `services.ollama.models` → `modelsDir` (modules/ollama.nix);
  Home Manager `qt.platformTheme.name` `"gtk"` → `"gtk3"` and an explicit
  `home.pointerCursor.enable` (home/apps.nix; in current HM `gtk` already means `gtk3`).
- Left on and flagged: `services.pipewire.jack.enable` (modules/audio.nix).
- Check: `nix flake check` exits 0 and the rebuilt log holds only the pipewire warning
- [x] holds — 2026-11-29: check exit 0, rebuild exit 0; the only `evaluation warning` left is
  `services.pipewire.jack.enable`; evals: `modelsDir` = /mnt/INLAND-500GB/ollama/models,
  `pointerCursor.enable` true, `qt.platformTheme.name` "gtk3"

#### 6. Cap wrappers must be ELF (netwatch, sniffnet)
- Check: the phase 4 build succeeds (a script source fails the system build);
  `nix path-info -r <toplevel> | grep security-wrapper-`
- [x] both wrappers exist — 2026-11-29: the 26.11 build passed and the closure holds security-wrapper-netwatch, security-wrapper-sniffnet and security-wrapper-pkexec (`sw/bin` holds the plain package binaries, not the wrappers)

#### 7. `programs.fuse`
- Check: `nix eval --raw .#nixosConfigurations.nixos-btw.config.programs.fuse.enable`,
  same on the baseline
- [x] same value — 2026-11-29: `programs.fuse.enable` is `true` in the 26.11 evaluation
  and `true` on the 26.05 baseline (rev 03d56c0); nothing to flag

#### 8. Version mentions in comments and docs
- `CLAUDE.md` (NixOS version, nvidia `stable` note, inputs line), `README.md` line 3,
  `home/default.nix` alias comment, `hosts/desktop/default.nix` Hyprland comments,
  `modules/apps/video-editing.nix` blender comment — state the 26.11 facts measured in
  step 3. State versions untouched.
- Check: `grep -rnE "26\.05" --include=*.nix --include=*.md . | grep -v templates/ | grep -v PLAN.md`
  lists only the two `stateVersion` lines and history comments that are still true
- [x] holds — 2026-11-29: 7 lines left; the two `stateVersion` lines plus history
  comments (flake.nix driver history, nvidia module Xid 69 note, stylix "restores the
  26.05 behaviour", opencode "release-26.05 pin ships 1.15.10", junos-mcp setuptools note)

### Phase 4 — Validation

#### 9. `nix flake check`
- Check: `nix flake check` exits 0 (log kept in `/tmp/opencode/upgrade2611/check.log`)
- [x] passes — 2026-11-29: exit 0, "all checks passed" (first run exited 1 on the removed
  `services.journald.extraConfig`, fixed in step 5b)

#### 10. Build the new system
- Check:
  `nix build .#nixosConfigurations.nixos-btw.config.system.build.toplevel -o /tmp/opencode/upgrade2611/result`
- [x] builds without sudo; eval warnings in the log are read and answered — 2026-11-29: exit 0; the six warnings are answered in step 5c
- Check: `nix store diff-closures /run/current-system <new store path> | head -80`
- [x] summary of what changes is recorded for the user — 2026-11-29: kernel 6.18.65, systemd 262.2, glibc 2.44, Nix 2.35.6, polkit 128, Chromium 158, Docker 29.9, libvirt 12.8, NetworkManager 1.58, ollama 0.40

#### 11. Review
- Check: `reviewer` subagent on `git -C ~/.omni-nix diff --cached`
- [x] findings fixed — 2026-11-29: verdict "ship"; unused `lib` argument removed from the nvidia module header; a second pass covered the step 5c hunks

#### 12. Stop and report
- Incompatibility list (fixed / flagged), build result, what the switch will activate,
      how to roll back. Ask for approval of `omni-apply` + reboot.
- [x] user decides — 2026-11-29: applied (`omni-apply` + reboot); health check clean

## Tests / verification

- No tests beyond the rebuild (repo rule). Proof = `nix flake check` + toplevel build.
- After the user's switch and reboot: `nixos-version`, `journalctl -b -p err`,
  `grep DynamicPowerManagement /proc/driver/nvidia/params` (expect 0),
  dashboard "apply wallpaper" button (pkexec path), bar and lock screen come up.

## Out of scope

- `templates/*/flake.nix` (separate flakes on `nixos-26.05`, own locks)
- Dropping the Hyprland / opencode / matugen / davinci unstable overrides
- The phantom-iowait and wallpaper-daemon items from earlier sessions
- `omni-update` (moving every input) — this plan moves only what the release needs

## Risks / open questions

- home-manager and stylix track moving branches until `release-26.11` appears; `omni-update`
  would pull new commits from them. Fix later by renaming the URLs (no lock churn beyond
  that input).
- The channel is hours old: some paths may be missing from the cache and build locally
  (slower switch, same result).
- A kernel change means the NVIDIA module is rebuilt and a reboot is required.
- Refuted by step 1: generation 58 equals a build of HEAD, so the `Starship` and `LLM Setup`
  commits are already running; the switch activates only the 26.11 changes.
- velocity: re-pinned to the checkout HEAD `b7d01a53` (see Housekeeping); with `follows` it
  also stopped pulling a second nixpkgs into the closure — dedup only, no rebuild-worthy
  change.
- Qt apps move from the legacy qtstyleplugins plugin to Qt's built-in GTK3 plugin (Home
  Manager change of 2026-06); `"gtk2"` restores the old look.
- `services.pipewire.jack.enable` was deprecated; replaced on 2026-11-29 by the `pw-jack`
  wrapper (see Housekeeping below).
- `home/artcraft/versions.json` only changes when `artcraft-upgrade` runs (the timer only
  *checks*: `autoUpgrade = false`); it is tracked because the module reads it at build time.

## After the plan (user)

1. `omni-apply` (= `sudo nixos-rebuild switch --flake ~/.omni-nix/#nixos-btw`), then reboot.
2. Rollback: previous entry in the boot menu, or `sudo nixos-rebuild switch --rollback`.
3. When `release-26.11` exists for home-manager and stylix: point both URLs at it and run
   `nix flake lock`.

## Housekeeping after the upgrade (2026-11-29, second pass)

Scope: delete the pins 26.11 made redundant, remove the last deprecated option, move the
templates to 26.11. No kernel, driver or state-version change — a switch is enough.

- `flake.nix`: the `nixpkgs-unstable` and `nixpkgs-davinci` inputs are gone. The channel
  ships Hyprland 0.57.2 + xdg-desktop-portal-hyprland 1.5.0, opencode 2.3.0 and matugen
  4.2.0 — identical to the lock they replaced — and davinci-resolve 21.1.2, one release
  newer than the 21.1.1 pin. `flake.lock` relocked; neither node remains.
- `hosts/desktop/default.nix`, `modules/apps/opencode.nix`, `modules/matugen.nix`,
  `modules/apps/video-editing.nix`: the `pkgs-unstable` imports and the davinci pin are
  gone; all four use the channel package.
- `modules/audio.nix`: `services.pipewire.jack.enable` (deprecated — it put the libjack shim
  on the global `LD_LIBRARY_PATH`) is replaced by `pkgs.pipewire.jack` in systemPackages;
  JACK clients run as `pw-jack <app>`.
- `templates/*/flake.nix` + their locks: nixos-26.05 → nixos-26.11, relocked.
- `CLAUDE.md`: the one-nixpkgs rule is documented.
- `flake.nix`: `nixos-hardware` and `velocity` now follow the system nixpkgs, so the lock
  holds a single `nixpkgs` node; `velocity` re-pinned to its checkout HEAD (`b7d01a5`).
- `core/default.nix`: `networking.firewall.checkReversePath = "loose"` pinned explicitly —
  26.11 changed the default, and docker/libvirt/tailscale route asymmetrically.
- Check: `nix flake check` exits 0; the toplevel builds; the log has no `evaluation warning:`
  line; davinci evaluates to 21.1.2; `sw/bin/pw-jack` exists and `/etc/set-environment` has
  no jack path.
- [x] holds — 2026-11-29: check exit 0; built
  `/nix/store/akm6dlszh8d3mshgz1sszz6fijfaxk85-nixos-system-nixos-btw-26.11.20261129.113c616`;
  0 evaluation warnings; diff-closures shows davinci-resolve 21.1.1 → 21.1.2 and libjack2
  leaving the closure, no other version moves. After the follows + `checkReversePath` work
  the final build is
  `/nix/store/19fwrdgcqz6jax01yi5ab0ma022irhzx-nixos-system-nixos-btw-26.11.20261129.113c616`
  (still 0 evaluation warnings; diff-closures only deduplicates velocity's second nixpkgs).
