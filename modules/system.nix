{ ... }:

{
  nixos.modules = { ... }: {
    networking.hostName = "aurora";
    time.timeZone = "Europe/Moscow";
    services.getty.autologinUser = "denishorn";

    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nix.settings.auto-optimise-store = true;
    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";
    };
    nixpkgs.config.allowUnfree = true;
  };
}
