# The dev shell every repo gets, and the options the other feature files feed into it.
{
  lib,
  flake-parts-lib,
  ...
}: let
  inherit (lib) mkOption types;
in {
  options.perSystem = flake-parts-lib.mkPerSystemOption ({
    config,
    pkgs,
    ...
  }: let
    cfg = config.nix-base;
  in {
    options.nix-base = {
      shell = {
        packages = mkOption {
          type = types.listOf types.package;
          default = [];
          description = "Tools on PATH in the dev shell.";
        };
        buildInputs = mkOption {
          type = types.listOf types.package;
          default = [];
          description = "Libraries to compile against. Needs a Nix compiler to be found (nixCompiler).";
        };
        inputsFrom = mkOption {
          type = types.listOf types.package;
          default = [];
          description = "Packages whose build inputs the shell should also get, e.g. [ config.packages.default ].";
        };
        env = mkOption {
          type = types.attrsOf types.str;
          default = {};
          description = "Environment variables set in the dev shell.";
        };
        shellHook = mkOption {
          type = types.lines;
          default = "";
          description = "Shell code run when the dev shell starts.";
        };
        nixCompiler = mkOption {
          type = types.bool;
          default = false;
          description = ''
            Build the shell with mkShell (Nix's compiler wrapper) instead of
            mkShellNoCC. Needed for buildInputs to reach the compiler. Off, the
            shell has no compiler, so on macOS Apple clang is used.
          '';
        };
      };

      just.enable = mkOption {
        type = types.bool;
        default = true;
        description = "Put just in the shell and format justfiles.";
      };

      assertions = mkOption {
        type = types.listOf (types.submodule {
          options = {
            assertion = mkOption {type = types.bool;};
            message = mkOption {type = types.str;};
          };
        });
        default = [];
        description = "Checked when the dev shell is evaluated, like NixOS assertions.";
      };
    };

    config = let
      failed = map (a: a.message) (lib.filter (a: !a.assertion) cfg.assertions);
      mkShell =
        if cfg.shell.nixCompiler
        then pkgs.mkShell
        else pkgs.mkShellNoCC;
      shell = mkShell {
        name = "dev";
        packages = cfg.shell.packages ++ lib.optional cfg.just.enable pkgs.just;
        inherit (cfg.shell) buildInputs inputsFrom env shellHook;
      };
    in {
      # flake-parts has no assertions of its own, so fail when the shell is used.
      devShells.default = lib.mkDefault (
        if failed == []
        then shell
        else throw "nix-base:\n${lib.concatMapStringsSep "\n" (m: "- ${m}") failed}"
      );
    };
  });
}
