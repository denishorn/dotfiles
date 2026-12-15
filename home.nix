{ config, pkgs, ... }:

{
  home.username = "denishorn";
  home.homeDirectory = "/home/denishorn";
  home.stateVersion = "26.05";
  wayland.windowManager.hyprland.systemd.enable = false;
  programs.bash = {
    enable = true;
    shellAliases = {
      ne = "echo GRR!!!";
    };
    profileExtra = ''
      if [ -z "$WAYLAND_DISPLAY" ] && [ "XDG_VTNR" = 1 ]; then
	exec uwsm start -S hyprland-uwsm.desktop
      fi
    '';
  };
  xdg.configFile."wezterm".source =
     config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/config/wezterm";
}
