# =============================================================================
# hypridle.nix — the idle daemon as a supervised systemd user service
# =============================================================================
# WHAT THIS REPLACES (previously started from configs/hypr/environment.lua):
#     sleep 2 && cp -n <ingested conf> ~/.cache/hypr/... && hypridle ... &
#
# Three problems with that old line:
#   1. No supervision — if hypridle ever crashed, NOTHING restarted it, so
#      screen-lock / suspend timers silently stopped working.
#   2. Duplicate instances — the `&` process survived Hyprland restarts, so a
#      second hypridle was spawned next to the old one on every restart.
#   3. Stale config — `cp -n` never overwrites an existing file, so after the
#      FIRST copy, every edit to configs/hypr/hypridle.conf was invisible to
#      the running daemon. (The ingested config is a plain read-only symlink;
#      hypridle can read it directly — the cache copy was never needed.)
#
# ONE START PATH. The unit mirrors the quickshell-bar unit (owned by the
# velocity flake): it is started EXPLICITLY by environment.lua's
# hyprland.start hook — after the session environment has been imported into
# the systemd user manager — and has NO Install section on purpose.
# That hook is the only start with a real ordering guarantee. Hyprland 0.57
# does start graphical-session.target natively, but concurrently with its own
# `import-environment` (two separate spawns in CCompositor::startCompositor),
# so a unit bound to that target can be forked before
# HYPRLAND_INSTANCE_SIGNATURE exists. A daemon started that way still runs,
# but every bare `hyprctl` in hypridle.conf (screen off, wake, resume) then
# fails silently. The bar hit exactly this race at every login until
# 2026-12-06. `PartOf` the target below is stop-propagation ONLY.
# The NixOS hypridle module (switched on implicitly by programs.hyprlock) is
# kept off in hosts/desktop/default.nix for the same reason: it would add
# that second start path. It used to be the only source of this unit's PATH —
# this file owns PATH now (see hypridlePath).
# =============================================================================
{ config, pkgs, lib, ... }:

let
  # Absolute path to the hypridle binary (home-manager profile symlink). A
  # systemd user service does NOT inherit the interactive shell's PATH, so the
  # path must be resolved here (velocity's own units resolve theirs the same way).
  hypridleBin = "/etc/profiles/per-user/${config.home.username}/bin/hypridle";

  # A systemd user service does NOT inherit the interactive shell's PATH, and
  # hypridle runs its listeners' commands by BARE name. hypridle.conf calls
  # exactly three that way — `hyprctl` (after_sleep, on-timeout, on-resume),
  # `loginctl` (before_sleep, on-timeout) and `sleep` (on-resume); everything
  # else in it is an absolute path, on purpose. So PATH resolves those three
  # and nothing else (the "closed set" hypridle.conf's comments rely on).
  # pkgs.hyprland is the compositor package this host runs (hosts/desktop:
  # programs.hyprland.package = pkgs.hyprland), so its hyprctl always speaks
  # the running compositor's protocol version.
  # LOCALE_ARCHIVE and TZDIR are not set here: the user manager exports both
  # from its own start, so every user unit inherits them.
  hypridlePath = lib.makeBinPath [
    pkgs.hyprland   # hyprctl
    pkgs.systemd    # loginctl
    pkgs.coreutils  # sleep
  ];

  # Defensive gate: block until the compositor's Wayland socket exists (same
  # pattern as wallpaper-engine's gate). hypridle talks the
  # ext-idle-notify Wayland protocol, so without a display it would die — and
  # with Restart=on-failure it would crash-loop until the socket appears.
  # 120 × 0.5 s = up to 60 s of waiting; normally it exits instantly because
  # environment.lua starts the unit only after the socket is live.
  hypridleWaitWayland = pkgs.writeShellApplication {
    name = "hypridle-wait-wayland";
    runtimeInputs = [ pkgs.coreutils ];   # seq, sleep, id
    text = ''
      rt="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      # Gate on the session-declared $WAYLAND_DISPLAY — NEVER hardcode the
      # socket name (this compositor creates wayland-1, not wayland-0).
      # `_` (not `i`): writeShellApplication runs shellcheck, which only
      # exempts `_` from its "unused variable" check (SC2034).
      for _ in $(seq 1 120); do
        # ''${VAR:-}: nounset-safe — writeShellApplication runs set -u, and a
        # bare $WAYLAND_DISPLAY aborts with "unbound variable" if the unit is
        # ever started before environment.lua's env import (same boot bug as
        # wallpaper-engine's gate, 2026-10-31). Latent here — this unit is
        # started explicitly AFTER the import — but guarded regardless.
        [ -n "''${WAYLAND_DISPLAY:-}" ] && [ -S "$rt/''${WAYLAND_DISPLAY:-}" ] && exit 0
        sleep 0.5
      done
      echo "hypridle-wait-wayland: timed out (WAYLAND_DISPLAY=''${WAYLAND_DISPLAY:-unset}, no socket in $rt)" >&2
      exit 1
    '';
  };
in
{
  # The hypridle PACKAGE lives here now (moved out of
  # modules/apps/desktop-apps.nix) so this module owns it end-to-end —
  # package + unit — exactly like home/quickshell.nix owns quickshell.
  home.packages = [ pkgs.hypridle ];

  systemd.user.services.hypridle = {
    Unit = {
      Description = "Hyprland idle daemon (screen lock / suspend timers)";
      # Stop-propagation ONLY — never a start binding (see the file header).
      # Hyprland stops graphical-session.target when it exits cleanly, so the
      # daemon stops with the session instead of surviving a compositor
      # restart with a stale HYPRLAND_INSTANCE_SIGNATURE; environment.lua
      # then starts it again, after the new instance's import.
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStartPre = "${hypridleWaitWayland}/bin/hypridle-wait-wayland";
      # Point straight at the INGESTED config — home/dotfiles.nix deploys it
      # as a read-only symlink into the Nix store, which hypridle can read
      # fine. No ~/.cache copy, so config edits always take effect on restart.
      # Logs go to the journal: `journalctl --user -u hypridle -f`
      # (the old ~/.local/state/hypr/hypridle.log redirect is gone).
      ExecStart = "${hypridleBin} -c ${config.home.homeDirectory}/.config/hypr/hypridle.conf";
      Restart = "on-failure";
      RestartSec = 3;
      # The PATH the NixOS module's drop-in used to supply — this unit owns
      # it now (see hypridlePath).
      Environment = [ "PATH=${hypridlePath}" ];
    };
    # NO Install/WantedBy — see the file header. environment.lua runs
    # `systemctl --user start hypridle` once per Hyprland start; starting an
    # already-active unit is a no-op, which also kills the duplicate-instance
    # bug for free.
  };
}
