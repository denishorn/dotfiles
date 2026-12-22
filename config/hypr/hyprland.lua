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
    gaps_in = 6,
    gaps_out = 12,
    border_size = 2,
    resize_on_border = false,
    allow_tearing = false,
    layout = "dwindle",
    col = {
      active_border = { colors = { rgb(colors.primary), rgb(colors.tertiary) }, angle = 45 },
      inactive_border = rgba(colors.outline_variant, "88"),
    },
  },

  decoration = {
    rounding = 14,
    rounding_power = 2,
    active_opacity = 1.0,
    inactive_opacity = 0.94,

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

  dwindle = {
    preserve_split = true,
  },

  misc = {
    force_default_wallpaper = -1,
    disable_hyprland_logo = true,
  },

  input = {
    kb_layout = "us,ru",
    kb_options = "grp:alt_shift_toggle",
    follow_mouse = 1,
    sensitivity = 0,
    touchpad = {
      natural_scroll = true,
    },
  },
})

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

hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + M", hl.dsp.exit())
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit"))

hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

for i = 1, 10 do
  local key = i % 10
  hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = tostring(i) }))
  hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = tostring(i) }))
end

hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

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
})
hl.window_rule({
  name = "helium-frosted-glass",
  match = { class = "^(helium)$" },
  opacity = "0.90 override 0.90 override 1.0 override",
})
