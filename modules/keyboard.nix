{ ... }:

let
  capslockAsCtrl = {
    capslock = "leftcontrol";
  };
  # Fn (Globe) emits KEY_FN; keyd turns a single press into KEY_COMPOSE,
  # which XKB's grp:menu_toggle uses to switch the us/ru layout.
  fnSwitchesLayout = {
    fn = "compose";
  };
in
{
  nixos.modules = { ... }: {
    services.xserver.xkb = {
      layout = "us,ru";
      options = "grp:menu_toggle,terminate:ctrl_alt_bksp";
    };

    # System-wide CapsLock -> Ctrl (full replacement) for all keyboards.
    # Apple keyboards additionally get macOS-like Cmd shortcuts.
    #
    # To narrow/confirm the matched keyboard, run: sudo keyd monitor
    # Then replace "05ac:*" with the exact "vendor:product" ID if needed.
    services.keyd = {
      enable = true;

      keyboards.default = {
        ids = [ "*" ];
        settings.main = capslockAsCtrl // fnSwitchesLayout;
      };

      keyboards.apple = {
        ids = [ "05ac:*" ];
        settings = {
          main = {
            leftmeta = "layer(mac_cmd)";
            rightmeta = "layer(mac_cmd)";

            # Apple function-row media keys (the SPI keyboard reports F1..F12).
            f1 = "brightnessdown";
            f2 = "brightnessup";
            f10 = "mute";
            f11 = "volumedown";
            f12 = "volumeup";
          } // capslockAsCtrl // fnSwitchesLayout;

          # Command layer: map Cmd+<key> to common Ctrl+<key> shortcuts.
          # Copy/paste/cut use Insert variants to avoid sending Ctrl+C (SIGINT) in terminals.
          "mac_cmd:C" = {
            c = "C-insert";
            v = "S-insert";
            x = "S-delete";

            a = "C-a";
            z = "C-z";
            s = "C-s";
            f = "C-f";
            r = "C-r";
            n = "C-n";
            t = "C-t";
            w = "C-w";
            q = "C-q";
            l = "C-l";
            p = "C-p";

            left = "home";
            right = "end";
            up = "C-home";
            down = "C-end";
            backspace = "C-u";
          };

          "mac_cmd+shift" = {
            z = "C-S-z";
            t = "C-S-t";
            n = "C-S-n";
            "[" = "C-pageup";
            "]" = "C-pagedown";
          };
        };
      };
    };
  };
}
