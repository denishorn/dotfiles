local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Wayland / Hyprland compatibility
config.enable_wayland = true
config.front_end = "WebGpu"

-- Font (installed by Stylix)
config.font = wezterm.font("JetBrainsMono Nerd Font")
config.font_size = 13.0

-- Minimal window chrome (Hyprland handles borders & tiling)
config.window_decorations = "NONE"
config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.use_fancy_tab_bar = false

config.window_padding = {
  left = 12,
  right = 12,
  top = 10,
  bottom = 10,
}

-- Frosted glass: terminal background opacity + Hyprland blur.
config.window_background_opacity = 0.82
config.audible_bell = "Disabled"

-- Colours are generated live by matugen and hot-reload alongside the config.
local colors_path = "/home/denishorn/.local/state/matugen/wezterm/colors.lua"
pcall(function()
  local ok, theme = pcall(dofile, colors_path)
  if ok and type(theme) == "table" then
    config.colors = theme
  end
  if wezterm.add_to_config_reload_watch_list then
    wezterm.add_to_config_reload_watch_list(colors_path)
  end
end)

return config
