# C and C++. One switch for both: the tools (clangd, clang-format, lldb) are the same.
{
  lib,
  flake-parts-lib,
  ...
}: {
  options.perSystem = flake-parts-lib.mkPerSystemOption {
    options.nix-base.languages.c = {
      enable = lib.mkEnableOption "C and C++";
      debugger.enable = lib.mkEnableOption "lldb and lldb-dap" // {default = true;};
      compileFlags = lib.mkOption {
        type = lib.types.nullOr (lib.types.listOf lib.types.str);
        default = null;
        example = ["-std=c++23" "-Iinclude"];
        description = ''
          When set, the shell writes these flags plus Nix's include paths to
          compile_flags.txt, so clangd finds the headers of buildInputs.
          Add compile_flags.txt to .gitignore.
        '';
      };
    };
  };

  config.perSystem = {
    config,
    pkgs,
    ...
  }: let
    cfg = config.nix-base.languages.c;
  in
    lib.mkIf cfg.enable {
      nix-base.shell = {
        # TEMP: lldb 23 doesn't build on macOS ("tool 'codesign' not found"). Go back to plain
        # pkgs.lldb once nixpkgs-unstable has https://github.com/NixOS/nixpkgs/pull/567008
        packages = [pkgs.clang-tools] ++ lib.optional cfg.debugger.enable pkgs.llvmPackages_22.lldb; # lldb provides lldb-dap
        # Linux has no compiler outside Nix. On macOS Apple clang is used unless a repo turns this on.
        nixCompiler = lib.mkDefault (!pkgs.stdenv.hostPlatform.isDarwin);
        # Only Apple's signed debugserver may attach to processes, and Nix's lldb
        # can't find it on its own, so point it at the Command Line Tools copy.
        env = lib.mkIf (cfg.debugger.enable && pkgs.stdenv.hostPlatform.isDarwin) {
          LLDB_DEBUGSERVER_PATH = lib.mkDefault "/Library/Developer/CommandLineTools/Library/PrivateFrameworks/LLDB.framework/Versions/A/Resources/debugserver";
        };
        shellHook = lib.mkIf (cfg.compileFlags != null) ''
          printf '%s\n' ${lib.escapeShellArgs cfg.compileFlags} $NIX_CFLAGS_COMPILE > compile_flags.txt
        '';
      };

      treefmt.programs.clang-format.enable = lib.mkDefault true; # reads .clang-format
    };
}
