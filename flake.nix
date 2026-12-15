{
  description = "Home flake";
  inputs = {
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-edge";
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };
  };
  outputs = { aurora, nixpkgs, home-manager, ... }: let
    system = aurora.inputs.nixpkgs.lib.nixosSystem {
      system = "aarch64-linux";
      modules = [
        aurora.inputs.apple-silicon.nixosModules.default
        aurora.nixosModules.default aurora.nixosModules.image aurora.nixosModules.installed
        { nixpkgs.overlays = [ aurora.inputs.apple-silicon.overlays.default aurora.overlays.default ]; }
        ./machine.nix 
	./owner.nix
	./configuration.nix
	./keyboard.nix
	home-manager.nixosModules.home-manager {
	  home-manager = {
	    useGlobalPkgs = true;
	    useUserPackages = true;
	    users.denishorn = import ./home.nix;
	    backupFileExtension = "backup";
	  };
	}
      ];
    };
  in { nixosConfigurations = { aurora = system; } // {
    ${system.config.networking.hostName} = system;
  }; };
}
