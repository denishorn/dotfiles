{ ... }:

{
  home.modules = { config, ... }: {
    xdg.configFile."wezterm".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/wezterm";
  };
}
