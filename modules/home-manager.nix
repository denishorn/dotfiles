{ config, inputs, ... }:

{
  nixos.modules = { ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      users.denishorn = {
        imports = [ config.home.modules ];
        home = {
          username = "denishorn";
          homeDirectory = "/home/denishorn";
          stateVersion = "26.05";
        };
      };
    };
  };
}
