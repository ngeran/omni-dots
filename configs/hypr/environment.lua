-- =============================================================================
-- environment.lua — Improved for NixOS + OLED Longevity
-- =============================================================================

MAIN_MOD     = "SUPER"
TERMINAL     = "ghostty"
FILE_MANAGER = "thunar"


-- ── Core Display & Cursor Scaling ────────────────────────────────────────────
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- ── Essential Wayland Session Variables ──────────────────────────────────────
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")

-- ── Graphics Pipeline & Hardware Acceleration ───────────────────────────────
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("CLUTTER_BACKEND", "wayland")
hl.env("SDL_VIDEODRIVER", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
-- GTK4 apps segfault when Hyprland re-sends linux-dmabuf feedback on output
-- reconfig (DPMS on after idle, hyprlock lock surface) — ghostty lost ALL its
-- sessions this way on 2026-10-20/21 (crash in linux_dmabuf_done; GTK4 bug,
-- closed upstream as won't-fix). GDK_DISABLE=dmabuf removes that code path.
-- Applies at next Hyprland start; ghostty must be spawned after it takes effect.
hl.env("GDK_DISABLE", "dmabuf")

-- ── Qt Application Configuration ─────────────────────────────────────────────
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_QPA_PLATFORMTHEME", "qt5ct")

-- ── Dark Mode Enforcement ─────────────────────────────────────────────────────
-- The GTK theme is deliberately NOT exported here: it comes from HM's
-- settings.ini (home/apps.nix). A session-wide GTK_THEME value would win over
-- it for every GTK app and pull libadwaita apps onto the GTK theme's sheet,
-- away from their own — the one Quickshell's gtk-4.0 palette recolors.
hl.env("GTK_APPLICATION_PREFER_DARK_THEME", "1")

-- ── Autostart Daemons ─────────────────────────────────────────────────────────
hl.on("hyprland.start", function()
  -- 1. Propagate Wayland vars to D-Bus and the systemd user session, then
  --    start the session services deterministically once the environment is
  --    imported. All are systemd user services (see home/velocity.nix — the
  --    bar unit now lives in the velocity flake — and home/hypridle.nix);
  --    chaining with && guarantees ordering without
  --    racing the import. exec_cmd is async, so this is a single shell chain.
  --    HYPRLAND_INSTANCE_SIGNATURE is included so services can find the
  --    compositor's IPC socket under $XDG_RUNTIME_DIR/hypr/<signature>/.
  --    Starting an already-running unit is a no-op, which also prevents
  --    duplicate instances across Hyprland restarts.
  hl.exec_cmd(
    "dbus-update-activation-environment --systemd WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP QT_QPA_PLATFORM GDK_BACKEND CLUTTER_BACKEND SDL_VIDEODRIVER"
      .. " && systemctl --user import-environment WAYLAND_DISPLAY HYPRLAND_INSTANCE_SIGNATURE XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_DESKTOP QT_QPA_PLATFORM GDK_BACKEND CLUTTER_BACKEND SDL_VIDEODRIVER"
      .. " && systemctl --user start quickshell-bar hypridle")

  -- 2. Dark mode: set GTK color-scheme via gsettings
  --    gtk-theme and icon-theme must MATCH home/apps.nix (adw-gtk3-dark,
  --    Papirus-Dark): plain GTK4 apps read them from dconf (libadwaita apps
  --    use their own stylesheet), and HM writes the same values at every
  --    switch — this re-runs them at each Hyprland start, so the old literal
  --    "Adwaita" can no longer silently override the HM-declared theme.
  hl.exec_cmd("gsettings set org.gnome.desktop.interface color-scheme prefer-dark")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface gtk-theme adw-gtk3-dark")
  hl.exec_cmd("gsettings set org.gnome.desktop.interface icon-theme Papirus-Dark")

  -- 3. Wallpaper daemon
  hl.exec_cmd("awww-daemon")
end)
