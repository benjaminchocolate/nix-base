# premake5 builds the project with make on this Mac and writes a Visual Studio
# solution for Windows graders, as in space-invaders-clone. `gen-vs` copies the
# libraries Nix provides into vendor/, since Visual Studio can't see the store.
{
  lib,
  flake-parts-lib,
  ...
}: let
  inherit (lib) mkOption types;
in {
  options.perSystem = flake-parts-lib.mkPerSystemOption {
    options.nix-base.vs = {
      enable = lib.mkEnableOption "the premake5 and Visual Studio solution workflow";
      action = mkOption {
        type = types.str;
        default = "vs2026";
        description = "premake5 action that gen-vs runs.";
      };
      vendor = mkOption {
        type = types.attrsOf (types.submodule {
          options = {
            src = mkOption {
              type = types.str;
              description = "Source tree to copy, e.g. \"\${pkgs.raylib.src}\".";
            };
            paths = mkOption {
              type = types.nullOr (types.listOf types.str);
              default = null;
              example = ["src" "LICENSE"];
              description = "Only copy these entries of src. Null copies all of it.";
            };
          };
        });
        default = {};
        description = "Copied by gen-vs to vendor/<name>, for premake5.lua to reference.";
      };
    };
  };

  config.perSystem = {
    config,
    pkgs,
    ...
  }: let
    cfg = config.nix-base.vs;
    copy = name: v:
      if v.paths == null
      then "cp -R ${lib.escapeShellArg "${v.src}/."} vendor/${name}/"
      else lib.concatMapStringsSep "\n" (p: "cp -R ${lib.escapeShellArg "${v.src}/${p}"} vendor/${name}/") v.paths;
    gen-vs = pkgs.writeShellApplication {
      name = "gen-vs";
      runtimeInputs = [pkgs.premake5];
      text = ''
        rm -rf vs vendor
        ${lib.concatMapAttrsStringSep "\n" (name: v: "mkdir -p vendor/${name}\n${copy name v}") cfg.vendor}
        # Files copied from the store are read-only, so the next rm -rf would fail.
        [ -d vendor ] && chmod -R u+w vendor
        premake5 ${cfg.action} --os=windows
      '';
    };
  in
    lib.mkIf cfg.enable {
      nix-base = {
        languages.c.enable = lib.mkDefault true;
        shell.packages = [pkgs.premake5 pkgs.gnumake gen-vs];
        assertions = [
          {
            assertion = !config.nix-base.cmake.enable;
            message = "vs and cmake both generate the build; turn one off.";
          }
        ];
      };

      treefmt.programs.stylua = {
        enable = lib.mkDefault true;
        # Match premake's DSL style: two spaces, `kind "ConsoleApp"` without parens
        settings = {
          indent_type = lib.mkDefault "Spaces";
          indent_width = lib.mkDefault 2;
          call_parentheses = lib.mkDefault "None";
        };
      };
    };
}
