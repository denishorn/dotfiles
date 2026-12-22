{
  description = "Aurora — dendritic NixOS dotfiles";

  inputs = {
    aurora.url = "github:aurora-silicon/nixos-aurora/channel-testing";
    nixpkgs.url = "nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "aurora/nixpkgs";
    };
    import-tree.url = "github:vic/import-tree";
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "aurora/nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ (inputs.import-tree ./modules) ];
    };
}
