# =============================================================================
# chromium.nix — the browser as a Home Manager program (was a bare system
# package in modules/apps/desktop-apps.nix)
# =============================================================================
# WHY A HOME-MANAGER "PROGRAM" INSTEAD OF A PACKAGE:
#   programs.chromium installs the browser AND renders its launch flags into
#   the desktop entry, so every way you launch it (launcher, dock, `chromium`)
#   gets the same arguments. With a bare package, flags would need a wrapper
#   script or be forgotten.
#
# THE THREE FLAGS (each fixes one real problem on this NVIDIA + Wayland box):
#
#   password-store=gnome-libsecret
#       Save passwords in gnome-keyring (enabled in hosts/desktop/default.nix)
#       instead of Chromium's fallback, which stores them UNENCRYPTED in
#       ~/.config/chromium/.../Login Data.
#
#   VaapiVideoDecodeLinuxGL
#       Use VA-API for video decode. Combined with nvidia-vaapi-driver +
#       LIBVA_DRIVER_NAME=nvidia (modules/nvidiagpu-compute.nix) this routes
#       YouTube & co through NVDEC on the RTX 5080 instead of the CPU.
#       Verify after switching: chrome://gpu → "Video Decode" should say
#       "Hardware accelerated".
#
#   ozone-platform-hint=auto
#       Prefer native Wayland over XWayland when the session is Wayland:
#       sharper rendering at fractional scales, no X11 round-trip. If some
#       site/app ever misbehaves, launch with
#       `chromium --ozone-platform=x11` to compare, and drop this flag.
#
# THE WEB-APP UN-HIDE TIMER (chromium-webapp-unhide.timer, every 30 s):
#       Chromium registers every web app installed from the browser (draw.io,
#       YouTube, ...) with a launcher file in
#       ~/.local/share/applications/chrome-<app id>-<profile>.desktop. Some of
#       those files get `NoDisplay=true` (why only some is an open upstream
#       question: flathub/org.chromium.Chromium#301), and Quickshell's
#       `DesktopEntries.applications` (what the bar's launcher lists) leaves
#       NoDisplay entries out, so the app cannot be found with SUPER+Space.
#       The timer removes that line as soon as it appears; the launcher picks
#       the entry up by itself, and Chromium keeps an entry visible once the
#       line is gone.
#       Verify: `systemctl --user list-timers | grep chromium-webapp-unhide`;
#       each unhidden file is named in the journal
#       (`journalctl --user -u chromium-webapp-unhide`).
# =============================================================================
{ pkgs, ... }:

let
  # How long a freshly installed web app can stay hidden, at most. One run
  # costs a few milliseconds (a glob and a grep over a handful of files).
  unhideInterval = "30s";

  webappUnhide = pkgs.writeShellApplication {
    name = "chromium-webapp-unhide";
    runtimeInputs = [ pkgs.coreutils pkgs.gnugrep pkgs.gnused ];   # date, stat; grep; sed
    text = ''
      dir="''${XDG_DATA_HOME:-$HOME/.local/share}/applications"
      # A file Chromium wrote moments ago may still be mid-copy; the next run
      # takes it.
      settled=$(( $(date +%s) - 5 ))

      # Only Chromium's web-app launchers (the id is 32 characters). Other
      # hidden entries there (url handlers and such) are none of our business.
      for file in "$dir"/chrome-????????????????????????????????-*.desktop; do
        [ -e "$file" ] || continue
        [ "$(stat -c %Y "$file")" -le "$settled" ] || continue
        if grep -qxF 'NoDisplay=true' "$file"; then
          sed -i '/^NoDisplay=true$/d' "$file"
          echo "unhid ''${file##*/}"
        fi
      done
    '';
  };
in
{
  programs.chromium = {
    enable = true;
    # (no `package` line — the module default IS pkgs.chromium)

    commandLineArgs = [
      "--password-store=gnome-libsecret"
      "--enable-features=VaapiVideoDecodeLinuxGL"
      "--ozone-platform-hint=auto"
    ];
  };

  systemd.user.services.chromium-webapp-unhide = {
    Unit.Description = "Un-hide Chromium web apps in the launcher";
    Service = {
      Type = "oneshot";
      ExecStart = "${webappUnhide}/bin/chromium-webapp-unhide";
    };
  };

  # Same cadence as artcraft-check.timer. OnStartupSec lies in the past
  # whenever the timer is activated (the user manager starts at login), so the
  # first run is immediate; OnUnitActiveSec repeats it.
  systemd.user.timers.chromium-webapp-unhide = {
    Unit.Description = "Periodic un-hide of Chromium web apps in the launcher";
    Timer = {
      OnStartupSec = unhideInterval;
      OnUnitActiveSec = unhideInterval;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
