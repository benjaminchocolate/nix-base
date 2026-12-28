# nix-base

A flake-parts module with the dev shell, formatter (treefmt) and git hooks
(gitleaks, aicommit2) that my project repos share. A repo turns on a language
with one switch.

```bash
nix flake init -t ~/Developer/nix-base
```

Then set switches in `flake.nix`, under `perSystem.nix-base`, and run `direnv allow`.

| Switch | Gives |
|---|---|
| `languages.c.enable` | clangd, clang-format, lldb-dap |
| `languages.python.enable` | python3, uv, ruff, basedpyright |
| `languages.java.enable` | jdk, jdtls, google-java-format |
| `vs.enable` | premake5 and `gen-vs` for a Visual Studio solution |
| `cmake.enable` | cmake, ninja |

Each option is described where it is declared, in `modules/`. `nix flake check`
runs the self-test in `tests/eval.nix`.
