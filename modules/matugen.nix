# =========================================================================
# MATUGEN — runtime wallpaper → Material-You color palette
# =========================================================================
# Hybrid theme architecture (see also modules/stylix.nix + home/stylix.nix):
#
#   • Stylix  = the COLD-BOOT seed. At build time it generates a base16
#               palette from wallpaper.jpg and bridges it into
#               ~/.config/quickshell/stylix-palette.json (read-only). Quickshell
#               loads it once on first boot / when no live theme is chosen.
#
#   • matugen = the RUNTIME generator. Quickshell runs `matugen image <live
#               wallpaper> --json hex` on demand and writes the result to the
#               LIVE channel (~/.cache/theme/colors.json) — NO rebuild. This is
#               what makes "custom palette from the active wallpaper" instant.
#
# Stylix stays (palette-only, autoEnable=false); matugen does not replace it,
# it complements it for live wallpaper changes. The two never fight: once a
# matugen (or preset/custom/manual) theme is active, Quickshell's clobber-guard
# (ThemeService.qml loadStylixSeed) skips the Stylix seed on later boots.
#
# From the channel since 2026-11-29: 26.11 ships matugen 4.2.0 with the
# working `image` subcommand, so the nixpkgs-unstable override that supplied
# it is gone (and, before that, the github:InioX/matugen flake input).
# History: the 26.05 channel still had 4.0.0, whose `image` subcommand was
# broken; unstable's 4.2.0 was binary-cached on cache.nixos.org, so no local
# Rust build either way.
# =========================================================================
{ pkgs, ... }:

{
  environment.systemPackages = [
    pkgs.matugen
  ];
}
