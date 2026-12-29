# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

NixOS flake for three hosts: `zephyrus` (ASUS G14 laptop, GNOME), `zephyrus-wsl` (personal WSL2 on the G14) and `heatwave-pro` (work box, NixOS in WSL2).

## Commands

```sh
nh os switch .                                                        # rebuild and activate the current host
nix build .#nixosConfigurations.<host>.config.system.build.toplevel   # build a host without activating
nix flake check                                                       # evaluate outputs, run formatting and lint checks
nix build .#checks.x86_64-linux.pre-commit                            # only the lint checks
nix build .#<package>                                                 # neovim, git, jujutsu, blood, grimoire, dev-ai
nix run .#neovim                                                      # try the wrapped Neovim
tack update                                                           # bump input pins
```

There are no tests. The lint hooks (deadnix, editorconfig-checker, nixfmt, stylua, typos) are defined in `modules/git-hooks.nix`.

## Architecture

**Module loading.** `flake.nix` imports every `.nix` file under `modules/` as a flake-parts module, so there are no import lists to maintain. Each file must therefore be a flake-parts module, including `hardware-configuration.nix`, which wraps the generated config in `flake.nixosModules.zephyrus-hardware`. Regenerating it with `nixos-generate-config` would drop that wrapper.

A new file is invisible to Nix until git knows about it. The repo is colocated with jj, so run `jj st` (or `git add`) before building.

**Composition.** Files register `flake.nixosModules.<name>`, and hosts pull them in by name through `self.nixosModules`:

- `profiles/base.nix` imports `common`, `git`, `jujutsu`, `neovim` and `dev-tools`, and declares `profile.identity` (VCS name and email).
- `profiles/desktop.nix` is `base` plus GNOME and audio.
- `zephyrus` uses `desktop`; `zephyrus-wsl` and `heatwave-pro` use `base` plus `wsl`.

**Wrapped programs, no home-manager.** Programs are configured with [nix-wrapper-modules](https://github.com/BirdeeHub/nix-wrapper-modules). The pattern (see `git.nix`, `jujutsu.nix`, `neovim.nix`) is a `perSystem` package with `lib.mkDefault` settings, plus a NixOS module that calls `.wrap` on that package to apply per-host options.

`perSystem` gets its own `pkgs`, set in `common.nix` with `allowUnfree`, independent of the hosts' `nixpkgs.config`.

**Inputs** are pinned by tack, not `flake.lock`. Declare them in `.tack/pins.toml`; `.tack/pins.lock.json` is what Nix reads, and `.tack/default.nix` is generated. All inputs that depend on nixpkgs follow the top-level pin.

`heatwave-pro` depends on Vector's internal GitHub (`nixpkgs-vector` input, `dev-ai` package), so evaluating or building it, and therefore `nix flake check`, can fail without access to that network.

## Neovim

The config is `config/nvim/init.lua`. Plugins are managed at runtime by `vim.pack` and locked in `nvim-pack-lock.json`, not packaged through Nix. External tools such as LSP servers come from `runtimePkgs` in `modules/neovim.nix`.

`profile.neovim.configDirectory` decides which config a host loads:

- A Nix path (the default, used by `zephyrus-wsl`) is copied into the store, so edits need a rebuild.
- A string path (`zephyrus` and `heatwave-pro` use `/home/jan/.config/nvim`) is read live from outside the repo.
