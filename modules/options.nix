{ lib, ... }:

{
  options = {
    nixos.modules = lib.mkOption {
      type = lib.types.deferredModule;
      default = { };
      description = "NixOS modules that compose this system.";
    };

    home.modules = lib.mkOption {
      type = lib.types.deferredModule;
      default = { };
      description = "Home Manager modules that compose the user profile.";
    };
  };
}
