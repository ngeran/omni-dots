# =========================================================================
# Creative apps — DaVinci Resolve + Blender  (home / user layer)
# =========================================================================
{ pkgs, ... }:

let
  # ---------------------------------------------------------------------
  # Resolve comes straight from the channel since 2026-11-29 (21.1.2, one
  # release newer than the 21.1.1 the old `nixpkgs-davinci` exact-rev pin
  # carried — that input is gone).
  #
  # History, so the trap is not re-opened: Blackmagic rotated the 21.1 zip
  # on S3 and upstream re-hashed it on 2026-09-11; the old local
  # `davinci-hash-fix` overlay is GONE and must NOT be resurrected — it
  # would override the current zip's hash and break the build. The pin
  # existed only because the then-current nixpkgs was older than the
  # re-hash; the channel is now ahead of it.
  # ---------------------------------------------------------------------
  davinci-pkg = pkgs.davinci-resolve;

  # Re-wrap the FHS package: Resolve's bundled Qt misbehaves under Hyprland's
  # mixed-DPI setup, so force xcb (not wayland) and a fixed 1.5 scale factor.
  davinci-wrapped = pkgs.symlinkJoin {
    name = "davinci-resolve-wrapped";
    paths = [ davinci-pkg ];
    nativeBuildInputs = [ pkgs.makeWrapper ];

    postBuild = ''
      # Remove the read-only binary symlink
      rm $out/bin/davinci-resolve

      # ...and replace it with a wrapper setting the Qt env
      makeWrapper ${davinci-pkg}/bin/davinci-resolve $out/bin/davinci-resolve \
        --set QT_QPA_PLATFORM xcb \
        --set QT_AUTO_SCREEN_SCALE_FACTOR 0 \
        --set QT_SCREEN_SCALE_FACTORS "1.5"

      if [ -f ${davinci-pkg}/share/applications/davinci-resolve.desktop ]; then
        rm -f $out/share/applications/davinci-resolve.desktop
        cp ${davinci-pkg}/share/applications/davinci-resolve.desktop $out/share/applications/davinci-resolve.desktop
        chmod +w $out/share/applications/davinci-resolve.desktop

        sed -i 's|^Exec=.*|Exec='"$out"'/bin/davinci-resolve %u|' $out/share/applications/davinci-resolve.desktop
      fi
    '';
  };
in
{
  home.packages = [
    davinci-wrapped
    pkgs.blender       # This remains on your standard 26.11 branch
  ];
}
