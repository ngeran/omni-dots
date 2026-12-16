-- =============================================================================
-- rules.lua — Window behavior, workspace mapping, and OLED overrides
-- =============================================================================

-- ── 1. Global System Fixes ───────────────────────────────────────────────────
hl.window_rule({
  name           = "suppress-maximize-events",
  match          = { class = ".*" },
  suppress_event = "maximize",
})

hl.window_rule({
  name     = "fix-xwayland-drags",
  match    = {
    class = "^$",
    title = "^$",
    xwayland = true,
    float = true,
  },
  no_focus = true,
})

-- ── 2. Creative Suite: DaVinci Resolve ───────────────────────────────────────
-- Resolve is an XWayland app. These rules ensure popups float and colors 
-- remain accurate despite global OLED dimming settings.

-- Main Application Window
hl.window_rule({
  name = "davinci-resolve-main",
  match = { class = "resolve" },
  -- OLED Override: We use the 'opacity' rule.
  -- Format: "active_value inactive_value"
  -- Setting both to 1.0 ensures Resolve never dims, keeping color grading accurate.
  opacity = "1.0 1.0", 
})

-- Dialogs & Popups
hl.window_rule({
  name = "davinci-resolve-popups",
  match = { 
    class = "resolve", 
    title = "^(Welcome to DaVinci Resolve|Project Manager|.*Preferences.*|.*Pop-up.*)$" 
  },
  float  = true,
  center = true,
  pin    = true,
})

-- ── 3. System Utilities & UI Surfaces ────────────────────────────────────────

hl.window_rule({
  name  = "move-hyprland-run",
  match = { class = "hyprland-run" },
  move  = "20 monitor_h-120",
  float = true,
})

-- Thunar opens its rename dialog as a separate GTK window with the same
-- window class as the main file manager. Float and center it so it appears
-- above Thunar instead of tiling next to it.
hl.window_rule({
  name  = "thunar-rename-dialog",
  match = {
    class = "^Thunar$",
    title = '^(Rename ".*"|Rename Multiple Files|Bulk Rename - Rename Multiple Files)$',
  },
  float  = true,
  center = true,
})

-- ── 4. Floating Overlays (Shared Logic) ───────────────────────────────────────
local overlay_base = {
  float       = true,
  pin         = true,
  center      = true,
  rounding    = 0,
  border_size = 1
}

-- 4.1 Standard TUI Overlays
local standard_tuis = { "impala-float", "bluetui-float", "wiremix-float" }

for _, cls in ipairs(standard_tuis) do
  local rule = { name = cls .. "-rule", match = { class = "^" .. cls .. "$" }, size = "900 650" }
  for k, v in pairs(overlay_base) do rule[k] = v end
  hl.window_rule(rule)
end

-- 4.2 Large / Custom Sized Overlays
local custom_floats = {
  ["keybinds-float"]  = "1100 700",
  ["fastfetch-float"] = "1250 700",
  ["btop-float"]      = "1000 700"
}

for cls, sz in pairs(custom_floats) do
  local rule = { name = cls .. "-rule", match = { class = "^" .. cls .. "$" }, size = sz }
  for k, v in pairs(overlay_base) do rule[k] = v end
  hl.window_rule(rule)
end

-- ── 5. VNC viewer (TigerVNC) ────────────────────────────────────────────────
-- The bar's nikos.vnc plugin launches `vncviewer -FullScreen`, but this build
-- does not honor the XWayland client's own fullscreen request at map time —
-- sessions opened tiled at half the output instead. Force the session window
-- fullscreen here (verified live 2026-11-20: the rule key engages `fullscreen`
-- where the argv flag does not). The pre-auth password dialog keeps a small
-- centered float instead of tiling into the top-left corner.

hl.window_rule({
  name = "vncviewer-auth-dialog",
  match = { class = "^Vncviewer$", title = "^VNC authentication$" },
  float  = true,
  center = true,
})

hl.window_rule({
  name = "vncviewer-session",
  match = { class = "^Vncviewer$", title = " - TigerVNC$" },
  fullscreen = true,
})
