{ ... }:

{
  nixos.modules = { ... }: {
    programs.hyprland = {
      enable = true;
      xwayland.enable = true;
      withUWSM = true;
    };

    # Wayland backend for Chromium-based browsers (Helium).
    environment.sessionVariables.NIXOS_OZONE_WL = "1";
  };
}
