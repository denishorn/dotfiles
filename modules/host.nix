{ config, inputs, ... }:

let
  system = inputs.aurora.inputs.nixpkgs.lib.nixosSystem {
    system = "aarch64-linux";
    modules = [
      inputs.aurora.inputs.apple-silicon.nixosModules.default
      inputs.aurora.nixosModules.default
      inputs.aurora.nixosModules.image
      inputs.aurora.nixosModules.installed
      {
        nixpkgs.overlays = [
          inputs.aurora.inputs.apple-silicon.overlays.default
          inputs.aurora.overlays.default
        ];
      }
      config.nixos.modules
    ];
  };
in
{
  flake.nixosConfigurations =
    { aurora = system; }
    // { ${system.config.networking.hostName} = system; };
}
