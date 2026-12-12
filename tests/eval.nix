# Evaluates a project flake per combination of switches and makes sure its dev
# shell evaluates, or fails with the expected assertion. Nothing is built.
{
  pkgs,
  nixpkgs,
  flake-parts,
  flakeModule,
}: let
  inherit (pkgs) lib;
  inherit (pkgs.stdenv.hostPlatform) system;

  # mkFlake wants a flake's inputs, with self among them.
  fakeInputs = {
    inherit nixpkgs;
    self = {
      inputs = {inherit nixpkgs;};
      outPath = ./..;
    };
  };

  shellOf = settings:
    (flake-parts.lib.mkFlake {inputs = fakeInputs;} {
      imports = [flakeModule];
      systems = [system];
      perSystem.nix-base = settings;
    })
    .devShells
    .${
      system
    }
    .default;

  evaluates = settings: (builtins.tryEval (shellOf settings).drvPath).success;

  cases = {
    base = evaluates {};
    c = evaluates {languages.c.enable = true;};
    c-flags =
      evaluates {languages.c.compileFlags = ["-std=c23"];}
      && evaluates {
        languages.c = {
          enable = true;
          compileFlags = ["-std=c23"];
        };
      };
    python = evaluates {languages.python.enable = true;};
    java = evaluates {languages.java.enable = true;};
    vs = evaluates {
      vs = {
        enable = true;
        vendor.raylib = {
          src = "${pkgs.raylib.src}";
          paths = ["src" "LICENSE"];
        };
      };
    };
    cmake = evaluates {cmake.enable = true;};
    all = evaluates {
      languages = {
        c.enable = true;
        python.enable = true;
        java.enable = true;
      };
      vs.enable = true;
    };
    vs-and-cmake-fails =
      !evaluates {
        vs.enable = true;
        cmake.enable = true;
      };
  };

  failed = lib.attrNames (lib.filterAttrs (_: ok: !ok) cases);
in
  if failed == []
  then pkgs.runCommand "nix-base-eval" {} "touch $out"
  else throw "nix-base eval tests failed: ${lib.concatStringsSep ", " failed}"
