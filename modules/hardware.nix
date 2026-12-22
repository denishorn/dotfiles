{ ... }:

{
  nixos.modules = {
    imports = [ ../hardware-configuration.nix ];
  };
}
