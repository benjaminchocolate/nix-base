{
  description = "Shared dev shell, formatter and git hooks for my project repos, as one flake-parts module";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Not following nixpkgs: its package needs the pnpm.configHook that unstable removed
    aicommit2 = {
      url = "github:tak-bro/aicommit2";
      inputs.flake-parts.follows = "flake-parts";
    };
  };

  outputs = inputs @ {flake-parts, ...}: let
    # importApply hands the module this flake's own inputs, so a repo that
    # imports it doesn't need git-hooks, treefmt-nix or aicommit2 as inputs.
    flakeModule = flake-parts.lib.importApply ./modules {localInputs = inputs;};
  in
    flake-parts.lib.mkFlake {inherit inputs;} {
      # This repo uses its own module, so `nix develop` here gets the same hooks.
      imports = [flakeModule];

      flake = {
        flakeModules.default = flakeModule;
        templates.default = {
          path = ./templates/default;
          description = "Project flake that imports nix-base";
          welcomeText = ''
            Turn on what the project needs in flake.nix (perSystem.nix-base), then run `direnv allow`.
          '';
        };
      };

      perSystem = {pkgs, ...}: {
        checks.eval = import ./tests/eval.nix {
          inherit pkgs flake-parts flakeModule;
          inherit (inputs) nixpkgs;
        };
      };
    };
}
