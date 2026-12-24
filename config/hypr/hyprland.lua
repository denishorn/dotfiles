-- Hyprland configuration (Lua, native for Hyprland 0.57+).
-- Colours and wallpaper are generated live from the current wallpaper by
-- matugen (see modules/home/matugen.nix and config/matugen). The fallback
-- palette below keeps Hyprland usable before the first matugen run.

local home = os.getenv("HOME")

local colors = {
  primary = "#cfbcff",
  on_primary = "#381e72",
  primary_container = "#4f378b",
  on_primary_container = "#eaddff",
  secondary = "#ccc2dc",
  on_secondary = "#332d41",
  secondary_container = "#4a4458",
  tertiary = "#efb8c8",
  on_tertiary = "#4a2532",
  tertiary_container = "#633b48",
  error = "#f2b8b5",
  surface = "#141218",
  on_surface = "#e6e0e9",
  surface_variant = "#49454f",
  on_surface_variant = "#cac4d0",
  surface_container_lowest = "#0f0d13",
  surface_container_low = "#1d1b20",
  surface_container = "#211f26",
  surface_container_high = "#2b2930",
  surface_container_highest = "#36343b",
  outline = "#938f99",
  outline_variant = "#49454f",
  shadow = "#000000",
  scrim = "#000000",
}

local ok, generated = pcall(require, home .. "/.local/state/matugen/hypr/colors.lua")
if ok and type(generated) == "table" then
  colors = generated
end

local function rgb(hex)
  return "rgb(" .. hex:gsub("#", "") .. ")"
end

local function rgba(hex, alpha)
  return "rgba(" .. hex:gsub("#", "") .. alpha .. ")"
end

local terminal = "kitty"
local fileManager = "dolphin"
local browser = "waterfox"

---------------------
---- MONITORS -------
---------------------

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

---------------------
---- WORKSPACES -----
---------------------

-- Always exactly nine numbered workspaces (1..9), kept alive even when empty.
for i = 1, 9 do
  hl.workspace_rule({
    workspace = tostring(i),
    persistent = true,
    animation = "slidevert",
  })
end

---------------------
---- ENVIRONMENT -----
---------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

---------------------
---- AUTOSTART -------
---------------------

hl.on("hyprland.start", function()
  -- Restores the saved wallpaper, regenerates the matugen palette and starts
  -- hyprpaper with the generated config.
  hl.exec_cmd("theme-apply --restore")
end)

---------------------
---- LOOK & FEEL -----
---------------------

hl.config({
  general = {
    gaps_in = 3,
    gaps_out = 4,
    border_size = 2,
    resize_on_border = false,
    allow_tearing = false,
    layout = "scrolling",
    no_focus_fallback = true,
    col = {
      active_border = { colors = { rgb(colors.primary), rgb(colors.tertiary) }, angle = 45 },
      inactive_border = rgba(colors.outline_variant, "00"),
    },
  },

  decoration = {
    rounding = 14,
    rounding_power = 2,
    active_opacity = 1.0,
    inactive_opacity = 0.94,
    dim_inactive = true,
    dim_strength = 0.33,

    shadow = {
      enabled = true,
      range = 16,
      render_power = 3,
      color = rgba(colors.shadow, "66"),
    },

    -- Frosted glass: blur behind translucent surfaces.
    blur = {
      enabled = true,
      ignore_opacity = true,
      size = 8,
      passes = 3,
      noise = 0.01,
      contrast = 0.9,
      brightness = 1.0,
      vibrancy = 0.2,
      vibrancy_darkness = 0.2,
      popups = true,
    },
  },

  animations = { enabled = true },

  -- Niri-style scrollable columns.
  scrolling = {
    fullscreen_on_one_column = true,
    column_width = 0.5,
    focus_fit_method = 1,
    follow_focus = 1,
    follow_min_visible = 0.4,
    explicit_column_widths = "0.333, 0.5, 0.667, 1.0",
    direction = "right",
    wrap_focus = false,
    wrap_swapcol = false,
  },

  misc = {
    force_default_wallpaper = -1,
    disable_hyprland_logo = true,
  },

  input = {
    kb_layout = "us,ru",
    kb_options = "grp:menu_toggle",
    follow_mouse = 1,
    sensitivity = 0,
    touchpad = {
      natural_scroll = true,
      disable_while_typing = true,
      scroll_factor = 1.0,
      tap_to_click = false,
      tap_and_drag = false,
      -- Clickfinger: 1 finger = left click, 2 fingers = right click,
      -- 3 fingers = middle click (tap-to-click stays disabled).
      clickfinger_behavior = true,
      middle_button_emulation = false,
    },
  },

  gestures = {
    workspace_swipe_create_new = false,
    workspace_swipe_forever = false,
    workspace_swipe_invert = true,
    -- m-relative navigation cycles through the nine persistent workspaces
    -- (r-relative hits the boundary at workspace 1 with create_new = false).
    workspace_swipe_use_r = false,
    -- Keep snap-to-grid so horizontal touchpad swipes move between columns in
    -- both directions; don't warp the pointer to the focused window afterward.
    scrolling = {
      move_snap_to_grid = true,
      move_snap_cursor = false,
    },
  },
})

-- Three-finger vertical swipe changes workspace.
hl.gesture({ fingers = 3, direction = "vertical", action = "workspace" })
-- Three-finger horizontal swipe scrolls windows in the current workspace.
hl.gesture({ fingers = 3, direction = "horizontal", action = "scroll_move" })

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "easeOutQuint" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "quick", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "quick", style = "fade" })

-----------------------
---- KEYBINDINGS -------
-----------------------

local mainMod = "SUPER"
local WORKSPACE_COUNT = 9

local function adjacent_workspace(step)
  local ws = hl.get_active_workspace()
  local id = ws and ws.id
  if type(id) ~= "number" then
    return nil
  end
  return tostring(((id - 1 + step) % WORKSPACE_COUNT) + 1)
end

local function switch_workspace(step)
  local target = adjacent_workspace(step)
  if not target then
    return { ok = true }
  end
  return hl.dispatch(hl.dsp.focus({ workspace = target }))
end

local function move_window_workspace(step)
  local target = adjacent_workspace(step)
  if not target then
    return { ok = true }
  end
  return hl.dispatch(hl.dsp.window.move({ workspace = target }))
end

-- h/l: previous/next scrolling column
local function focus_column(dir)
  return function()
    return hl.dispatch(hl.dsp.layout("focus " .. dir))
  end
end

-- j/k: move within the current column; if there is no window above/below,
-- switch to the neighbouring workspace (wrapping across 1..9).
local function focus_vertical(dir, step)
  return function()
    local res = hl.dispatch(hl.dsp.layout("focus " .. dir))
    if res and res.ok then
      return res
    end
    return switch_workspace(step)
  end
end

-- Toggle the focused tiled column between its current width and full workspace
-- width by resizing the column itself, not through Hyprland's fullscreen/maximized
-- state (which fades/hides the other windows on the workspace).
local fullsizeRestore = {}

local function toggle_fullsize()
  local w = hl.get_active_window()
  local col = w and w.layout and w.layout.column
  if not col then
    return { ok = true }
  end

  local previous = fullsizeRestore[w.address]
  if previous then
    fullsizeRestore[w.address] = nil
    return hl.dispatch(hl.dsp.layout(string.format("colresize %.4f", previous)))
  end

  if col.width >= 0.999 then
    return { ok = true }
  end

  fullsizeRestore[w.address] = col.width
  return hl.dispatch(hl.dsp.layout("colresize 1.0"))
end

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + m", toggle_fullsize)

hl.bind(mainMod .. " + h", focus_column("l"))
hl.bind(mainMod .. " + l", focus_column("r"))
hl.bind(mainMod .. " + k", focus_vertical("u", -1))
hl.bind(mainMod .. " + j", focus_vertical("d", 1))

-- Move the focused window/column left/right along the scrolling tape.
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.layout("swapcol l"))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.layout("swapcol r"))

-- Resize the focused column in 5% steps (any width, not just presets).
hl.bind(mainMod .. " + CTRL + h", hl.dsp.layout("colresize -0.05"), { repeating = true })
hl.bind(mainMod .. " + CTRL + l", hl.dsp.layout("colresize +0.05"), { repeating = true })

-- Move the focused window to the previous/next workspace (follows focus).
hl.bind(mainMod .. " + SHIFT + k", function() return move_window_workspace(-1) end)
hl.bind(mainMod .. " + SHIFT + j", function() return move_window_workspace(1) end)

for i = 1, WORKSPACE_COUNT do
  hl.bind(mainMod .. " + " .. i, hl.dsp.focus({ workspace = tostring(i) }))
  hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = tostring(i) }))
end

hl.bind(mainMod .. " + mouse_down", function() return switch_workspace(1) end)
hl.bind(mainMod .. " + mouse_up", function() return switch_workspace(-1) end)
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/brightness up"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(home .. "/.config/hypr/scripts/brightness down"), { locked = true, repeating = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), { locked = true, repeating = true })

-----------------------
---- WINDOW RULES -----
-----------------------

-- Frosted glass across both browsers: translucent window + compositor blur.
hl.window_rule({
  name = "waterfox-frosted-glass",
  match = { class = "^(waterfox)$" },
  opacity = "0.88 override 0.88 override 1.0 override",
  -- Qwant's new-tab page clips content at 0.5; give Waterfox room by default.
  -- Other windows keep the 0.5 default, so columns can have mixed widths.
  scrolling_width = 0.67,
})
hl.window_rule({
  name = "helium-frosted-glass",
  match = { class = "^(helium)$" },
  opacity = "0.66 override 0.58 override 1.0 override",
})
hl.window_rule({
  name = "floating-soft-dim",
  match = { float = true },
  -- Hyprland has no per-window dim_strength; skip the 33% dim and use 15%
  -- inactive transparency for floating windows instead.
  no_dim = true,
  opacity = "1.0 override 0.85 override 1.0 override",
})
