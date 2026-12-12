# Git hooks from git-hooks.nix. The dev shell installs them when it starts.
{localInputs}: {
  lib,
  flake-parts-lib,
  ...
}: {
  options.perSystem = flake-parts-lib.mkPerSystemOption {
    options.nix-base.hooks = {
      gitleaks.enable = lib.mkEnableOption "the gitleaks secret scan before each commit" // {default = true;};
      aicommit2.enable =
        lib.mkEnableOption ''
          drafting the commit message with aicommit2. Uses the config in
          ~/.config/aicommit2 (home-manager in nix-config); without it the draft
          fails and you write the message yourself
        ''
        // {default = true;};
    };
  };

  config.perSystem = {
    config,
    pkgs,
    system,
    ...
  }: let
    cfg = config.nix-base.hooks;
    aicommit2 = localInputs.aicommit2.packages.${system}.default or null;
  in {
    pre-commit.settings.hooks = {
      gitleaks.enable = lib.mkDefault cfg.gitleaks.enable;
      treefmt = {
        enable = lib.mkDefault true;
        package = config.treefmt.build.wrapper;
      };
      # Drafts the message, then git opens the editor on it. pre-commit passes the
      # commit source in an env var, not as the argument aicommit2 checks to skip -m.
      # A failed draft (no config yet, expired claude login) never blocks the commit.
      aicommit2 = lib.mkIf (cfg.aicommit2.enable && aicommit2 != null) {
        enable = lib.mkDefault true;
        name = "draft commit message";
        entry = toString (
          pkgs.writeShellScript "aicommit2-hook" ''
            # prek runs hooks in a 0-column terminal, where aicommit2's spinner
            # redraws forever (full CPU, prek buffering it past 1 GB)
            [ -t 1 ] && ${pkgs.coreutils}/bin/stty cols 100 <&1 2>/dev/null
            ${lib.getExe aicommit2} --hook-mode "$1" ''${PRE_COMMIT_COMMIT_MSG_SOURCE:+"$PRE_COMMIT_COMMIT_MSG_SOURCE"} ||
              echo "aicommit2 failed, so write the message yourself" >&2
          ''
        );
        stages = ["prepare-commit-msg"];
        always_run = true;
      };
    };

    nix-base.shell = {
      packages = config.pre-commit.settings.enabledPackages;
      shellHook = lib.mkBefore config.pre-commit.shellHook;
    };
  };
}
