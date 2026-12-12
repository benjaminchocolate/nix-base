# treefmt is the one formatter: `nix fmt`, `treefmt` in the shell, the
# pre-commit hook and `nix flake check` all run it, so they can't disagree.
# Each language file turns on its own formatter. Everything here is mkDefault,
# so a repo can turn one off with `treefmt.programs.<name>.enable = false`.
{lib, ...}: {
  perSystem = {config, ...}: {
    treefmt = {
      projectRootFile = lib.mkDefault "flake.nix";
      programs = {
        alejandra.enable = lib.mkDefault true;
        just.enable = lib.mkDefault config.nix-base.just.enable;
        keep-sorted.enable = lib.mkDefault true; # sorts the lists marked with its start and end comments
        shfmt = {
          enable = lib.mkDefault true;
          indent_size = lib.mkDefault 2; # tabs otherwise
        };
        taplo.enable = lib.mkDefault true;
        yamlfmt = {
          enable = lib.mkDefault true;
          settings.formatter.retain_line_breaks_single = lib.mkDefault true;
        };
      };
    };

    nix-base.shell.packages = [config.treefmt.build.wrapper];
  };
}
