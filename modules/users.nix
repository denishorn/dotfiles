{ ... }:

{
  nixos.modules = { ... }: {
    users.users.denishorn = {
      isNormalUser = true;
      extraGroups = [ "wheel" "networkmanager" ];
    };
  };
}
