{ ... }:

{
  nixos.modules = { ... }: {
    networking.hostName = "aurora";
    time.timeZone = "Europe/Moscow";
    services.getty.autologinUser = "denishorn";

    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nixpkgs.config.allowUnfree = true;
  };
}
