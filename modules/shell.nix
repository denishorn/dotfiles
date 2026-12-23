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

      # Auto-start Hyprland from the autologin VT when no compositor is running.
      # This launches start-hyprland directly (manual launch mode, no UWSM).
      loginShellInit = ''
        if [ -z "$WAYLAND_DISPLAY" ] && [ -n "''${XDG_VTNR:-}" ]; then
          exec start-hyprland
        fi
      '';
    };
  };
}
