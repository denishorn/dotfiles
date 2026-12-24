{ ... }:

{
  home.modules = { config, ... }: {
    xdg.configFile."fastfetch".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/config/fastfetch";
  };
}
