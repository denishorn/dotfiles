{ ... }:

{
  home.modules = { config, ... }: {
    xdg.configFile."kitty".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/kitty";
  };
}
