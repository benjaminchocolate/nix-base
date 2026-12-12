# The flake-parts module that repos import as nix-base.flakeModules.default.
# Every feature file is always imported; each one only does something when its
# enable switch is on (lib.mkIf), so a repo just flips switches.
{localInputs}: {
  lib,
  flake-parts-lib,
  ...
}: {
  imports = [
    localInputs.git-hooks.flakeModule
    localInputs.treefmt-nix.flakeModule
    ./shell.nix
    ./formatting.nix
    (flake-parts-lib.importApply ./hooks.nix {inherit localInputs;})
    ./languages/c.nix
    ./languages/python.nix
    ./languages/java.nix
    ./cmake.nix
    ./vs.nix
  ];

  # A repo that needs another system sets `systems` itself, which replaces this.
  systems = lib.mkDefault [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-linux"
  ];
}
