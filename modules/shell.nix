{ ... }:

{
  nixos.modules = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      ripgrep
      fzf
      eza
      fastfetch
    ];

    environment.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
      FZF_DEFAULT_OPTS = "--delimiter=: --bind='enter:become($EDITOR {1} +{2})'";
    };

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
        battery-status = "upower -i /org/freedesktop/UPower/devices/battery_macsmc_battery";
      };

      # Auto-start Hyprland only on VT 1 (or VT 0 if reported) and only from
      # an agetty `login` process. Display managers (plasmalogin) also run
      # login shells through wayland-session, so the parent check prevents
      # hijacking the KDE greeter/session; other VTs stay plain shells.
      # This launches start-hyprland directly (manual mode, no UWSM).
      loginShellInit = ''
        if [ -z "$WAYLAND_DISPLAY" ] \
          && { [ "''${XDG_VTNR:-}" = "1" ] || [ "''${XDG_VTNR:-}" = "0" ]; } \
          && [ "$(cat "/proc/$PPID/comm" 2>/dev/null)" = "login" ]; then
          exec start-hyprland
        fi
      '';
    };
  };
}
