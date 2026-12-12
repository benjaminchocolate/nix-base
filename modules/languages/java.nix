{
  lib,
  flake-parts-lib,
  ...
}: {
  options.perSystem = flake-parts-lib.mkPerSystemOption ({pkgs, ...}: {
    options.nix-base.languages.java = {
      enable = lib.mkEnableOption "Java";
      package = lib.mkPackageOption pkgs "jdk" {};
    };
  });

  config.perSystem = {
    config,
    pkgs,
    ...
  }: let
    cfg = config.nix-base.languages.java;
  in
    lib.mkIf cfg.enable {
      nix-base.shell = {
        packages = [cfg.package pkgs.jdt-language-server];
        env.JAVA_HOME = lib.mkDefault "${cfg.package.home}"; # a derivation on macOS, a path string on Linux
      };

      treefmt.programs.google-java-format.enable = lib.mkDefault true;
    };
}
