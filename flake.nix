rec {
  description = "EFI stub for reboot to windows";

  inputs = {
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    flake-compat.url = "https://git.lix.systems/lix-project/flake-compat/archive/main.tar.gz";
  };

  outputs =
    inputs@{ flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      _module.args = { inherit nixConfig; };
      systems = [ "x86_64-linux" ];
      debug = true;
      imports = [
        ./treefmt.nix
        ./nixpkgs.nix
      ];

      perSystem =
        { pkgs, ... }:
        let
          package = pkgs.callPackage ./package.nix { };
        in
        {
          devShells.default = pkgs.callPackage ./devshell.nix { };
          packages = {
            default = package;
            reboot-to-windows = package;
          };
        };
    };

  nixConfig = {
    trusted-users = [ "@wheel" ];
    extra-experimental-features = [
    ];
    accept-flake-config = true;
    extra-substituters = [
    ];
    extra-trusted-public-keys = [
    ];
  };
}
