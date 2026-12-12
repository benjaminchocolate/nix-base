{
  lib,
  flake-parts-lib,
  ...
}: {
  options.perSystem = flake-parts-lib.mkPerSystemOption ({pkgs, ...}: {
    options.nix-base.languages.python = {
      enable = lib.mkEnableOption "Python";
      package = lib.mkPackageOption pkgs "python3" {};
      uv.enable = lib.mkEnableOption "uv for dependencies and virtualenvs" // {default = true;};
    };
  });

  config.perSystem = {
    config,
    pkgs,
    ...
  }: let
    cfg = config.nix-base.languages.python;
  in
    lib.mkIf cfg.enable {
      nix-base.shell = {
        packages = [cfg.package pkgs.basedpyright pkgs.ruff] ++ lib.optional cfg.uv.enable pkgs.uv;
        # Keep uv on the Python above instead of downloading its own builds,
        # which are dynamically linked and don't run on NixOS.
        env = lib.mkIf cfg.uv.enable {
          UV_PYTHON = lib.mkDefault (lib.getExe cfg.package);
          UV_PYTHON_DOWNLOADS = lib.mkDefault "never";
        };
      };

      treefmt.programs = {
        ruff-format.enable = lib.mkDefault true;
        ruff-check.enable = lib.mkDefault true; # applies the fixes ruff marks safe
      };
    };
}
