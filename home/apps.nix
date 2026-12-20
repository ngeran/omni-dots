{ pkgs, lib, ... }:

{
  # ── 1. The Pointer Engine (The "Source of Truth") ──────────────────────────
  home.pointerCursor = {
    enable = true; # explicit: inferring it from the block is deprecated in HM
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  # ── 2. GTK Configuration ────────────────────────────────────────────────────
  gtk = {
    enable = true;
    theme = {
      # adw-gtk3-dark is the only theme whose GTK3 rules read named colors
      # (`@window_bg_color` …), so the palette Quickshell writes to
      # ~/.config/gtk-3.0/gtk.css (velocity: settings/lib/theme-sync.mjs)
      # actually paints Thunar and every other GTK3 app. Adwaita-dark
      # hard-codes its colors, which is why GTK3 apps stayed grey next to
      # Chromium. Paired with configs/hypr/environment.lua, which must not
      # export a session-wide theme (it would override this value).
      # `lib.mkForce` because Stylix's GTK target sets this same option to
      # "adw-gtk3". It is off today (`autoEnable = false`, modules/stylix.nix);
      # the force keeps this value should it ever be switched on.
      name = lib.mkForce "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    # NOTE: no `cursorTheme` here, and no gtk3/gtk4 extraConfig cursor blocks
    # (there used to be three copies of the cursor setting in this file).
    # `home.pointerCursor` above with gtk.enable=true already injects
    # gtk.cursorTheme AND writes gtk-cursor-theme-name/-size into the GTK3 and
    # GTK4 settings.ini files — verified in Home Manager's
    # modules/config/home-cursor.nix. One source of truth: the block above.
  };

  # ── 2b. Dark mode for GTK4 / libadwaita + Chromium ──────────────────────────
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  # ── 3. Cursor environment variables for Hyprland ────────────────────────────
  # XCURSOR_THEME/SIZE are deliberately NOT repeated here — home.pointerCursor
  # (section 1) exports both automatically for every session. HYPRCURSOR_* is
  # Hyprland-specific and Home Manager does not know about it, so it needs the
  # manual export for hyprcursor-based apps inside the compositor.
  home.sessionVariables = {
    HYPRCURSOR_THEME = "Bibata-Modern-Classic";
    HYPRCURSOR_SIZE = "24";
  };

  # ── 4. Qt Engine Overrides ──────────────────────────────────────────────────
  # NOTE: Stylix's per-app targets need no explicit disabling here — the
  # system-level `stylix.autoEnable = false` (modules/stylix.nix) already
  # turns every target off; this HM-level config would just restate it.
  qt = {
    enable = true;
    # Tells Stylix that your custom GTK-engine mapping wins! `gtk3` is Qt's
    # built-in GTK platform theme; `gtk` is Home Manager's deprecated name for
    # it (the legacy qtstyleplugins look is `gtk2` since 2026-06).
    platformTheme.name = lib.mkForce "gtk3";
    # Tells Stylix that your explicit Adwaita style wins!
    style.name = lib.mkForce "adwaita-dark";
  };
}
