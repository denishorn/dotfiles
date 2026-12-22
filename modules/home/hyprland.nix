{ ... }:

{
  home.modules = { config, ... }: {
    xdg.configFile."hypr/hyprland.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/hypr/hyprland.lua";
  };
}
