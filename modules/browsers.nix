{ ... }:

{
  nixos.modules = { ... }: {
    # Helium reads managed policies from /etc/chromium/policies/managed.
    # Point the theme policy at the matugen-generated file so the browser
    # colour follows the current wallpaper and can be refreshed at runtime.
    system.activationScripts.heliumPolicy = ''
      mkdir -p /etc/chromium/policies/managed
      ln -sfn /home/denishorn/.local/state/matugen/helium-theme.json /etc/chromium/policies/managed/helium-theme.json
    '';
  };
}
