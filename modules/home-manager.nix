{ config, inputs, ... }:

{
  nixos.modules = { ... }: {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      # KDE rewrites ~/.gtkrc-2.0 as a regular file, so every switch needs to
      # back it up again; overwrite the previous .backup instead of failing.
      overwriteBackup = true;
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
