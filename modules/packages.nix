{ ... }:

{
  nixos.modules = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      tree
      wget
      git
      neovim
      kitty
      wezterm
      hyprpaper
      quickshell
      matugen
      # (opencode.overrideAttrs (old: {
      #  node_modules = old.node_modules.overrideAttrs {
      #    outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
      #  };
      #}))
      opencode
      (callPackage ../packages/waterfox.nix {
        profileDir = "/home/denishorn/.local/share/waterfox/profile";
      })
      (callPackage ../packages/helium.nix { })
    ];
  };
}
