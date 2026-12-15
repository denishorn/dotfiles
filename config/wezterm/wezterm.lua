local wezterm = require("wezterm")
local config = wezterm.config_builder()

-- Wayland / Hyprland compatibility
config.enable_wayland = true
config.front_end = "WebGpu"

-- Font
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

-- Color scheme & subtle background transparency
config.color_scheme = "Catppuccin Mocha"
config.window_background_opacity = 0.92

-- Disable audible bell
config.audible_bell = "Disabled"

return config
