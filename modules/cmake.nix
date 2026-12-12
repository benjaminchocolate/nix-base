# Here mostly as the other side of the vs assertion. Turn it on for a CMake repo.
{
  lib,
  flake-parts-lib,
  ...
}: {
  options.perSystem = flake-parts-lib.mkPerSystemOption {
    options.nix-base.cmake.enable = lib.mkEnableOption "CMake and Ninja";
  };

  config.perSystem = {
    config,
    pkgs,
    ...
  }:
    lib.mkIf config.nix-base.cmake.enable {
      nix-base = {
        languages.c.enable = lib.mkDefault true;
        shell.packages = [pkgs.cmake pkgs.ninja];
      };
      treefmt.programs.cmake-format.enable = lib.mkDefault true;
    };
}
