{
  description = "A project using nix-base";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    nix-base = {
      # Over SSH because the repo is private; if it goes public, use github:benjaminchocolate/nix-base
      url = "git+ssh://git@github.com/benjaminchocolate/nix-base";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake {inherit inputs;} {
      imports = [inputs.nix-base.flakeModules.default];

      perSystem = {pkgs, ...}: {
        nix-base = {
          languages.c.enable = false;
          languages.python.enable = false;
          languages.java.enable = false;
          vs.enable = false;
          # shell.packages = [pkgs.hello];
        };
      };
    };
}
