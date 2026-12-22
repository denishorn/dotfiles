{ ... }:

{
  nixos.modules = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      ripgrep
      fzf
      eza
    ];

    programs.zoxide = {
      enable = true;
      # Replaces `z` with a smarter `cd`.
      flags = [ "--cmd" "cd" ];
    };

    programs.fzf = {
      keybindings = true;
      fuzzyCompletion = true;
    };

    programs.bash = {
      shellAliases = {
        ls = "eza --icons --group-directories-first";
        ll = "eza -lah --icons --group-directories-first";
        la = "eza -a --icons --group-directories-first";
        lt = "eza --tree --icons --level=2";
      };

      # Start Hyprland from the autologin TTY when no compositor is running.
      loginShellInit = ''
        if [ -z "$WAYLAND_DISPLAY" ] && [ "$XDG_VTNR" = 1 ]; then
          exec uwsm start -S hyprland-uwsm.desktop
        fi
      '';
    };
  };
}
