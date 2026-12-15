# nixconf

<!-- editorconfig-checker-disable -->
```text
          _                       ____
   ____  (_)  ___________  ____  / __/
  / __ \/ / |/_/ ___/ __ \/ __ \/ /_
 / / / / />  </ /__/ /_/ / / / / __/
/_/ /_/_/_/|_|\___/\____/_/ /_/_/
```
<!-- editorconfig-checker-enable -->

**Two machines, one flake, zero `flake.lock`.**

My NixOS setup, built around three things it refuses to have: an import list,
a lockfile in the usual place, and home-manager.

## The machines

| Host           | What it is                   | Built from               |
| -------------- | ---------------------------- | ------------------------ |
| `zephyrus`     | ASUS G14, GNOME, silent boot | `desktop`, `ghostty`     |
| `heatwave-pro` | Work box, NixOS inside WSL2  | `base`, `wsl`, `ghostty` |

```mermaid
graph LR
  zephyrus --> desktop --> base
  hw["heatwave-pro"] --> base
  hw --> wsl
  zephyrus --> ghostty
  hw --> ghostty
  base --> common
  base --> git
  base --> jujutsu
  base --> neovim
  base --> helix
  base --> dev["dev-tools"]
```

## Three refusals

**No import list.** [import-tree] turns every `.nix` file under `modules/` into
a [flake-parts] module. Dropping a file into the directory is the whole
registration step. `flake.nix` is 20 lines and never changes.

**No `flake.lock`.** `flake.nix` has no `inputs` at all. Pins live in
`.tack/pins.toml`, get locked into `.tack/pins.lock.json`, and are resolved by
a plain Nix file. One `all_follow` line makes every input share one nixpkgs.

**No home-manager.** Git, jujutsu, helix, neovim and ghostty are
[wrapper-modules] packages with their config baked into the wrapper. Nothing
is symlinked into `$HOME`, and the programs work the same for any user on any
machine.

## Try before you clone

A side effect of that last refusal: the editors are ordinary flake packages.

```sh
nix run github:jla2000/nixconf#helix
nix run github:jla2000/nixconf#neovim   # nightly, plugins arrive on first start
```

`#git` and `#jujutsu` exist too, but they sign commits as me. Maybe don't.

## Driving it

```sh
nh os switch .                                 # rebuild the host you are on
sudo nixos-rebuild switch --flake .#zephyrus   # the long way round
tack update                                    # bump the pins
nix flake check                                # nixfmt, stylua, editorconfig
```

## Small pleasures

- **Neovim, frozen or live.** `profile.neovim.configDirectory` takes a path
  (copied into the store, reproducible) or a string (read at runtime). Both
  hosts point it at `~/.config/nvim`, so tweaking a keymap never costs a
  rebuild.
- **One identity switch.** `profile.identity` sets name and email for git and
  jujutsu together. The work host overrides it in two lines.
- **`how`.** `how find the ten biggest files here` asks Claude for a single
  shell command, prints it, and runs it only after a `y`.
- **Rust in the userland.** `sudo-rs`, uutils coreutils, `eza` for `ls`, fish
  with vi keys.

## The closure diet

Every cut is annotated in the source with what it saved.

| Cut                                    | Saved    |
| -------------------------------------- | -------- |
| `doc`/`info` outputs and NixOS manual  | ~900 MiB |
| 32-bit graphics stack on `zephyrus`    | 810 MiB  |
| Orca, speech-dispatcher, mbrola voices | 750 MiB  |
| Neovim's ruby provider                 | 41 MiB   |

## WSL scar tissue

`modules/wsl.nix` and the `heatwave-pro` host are mostly comments explaining
why each line exists. Highlights:

- A conditional tmpfs on `/mnt/shared_memory`, because without it every WSLg
  window silently falls back to copy mode.
- journald capped at 500M. WSL never shuts down cleanly, so dirty journals
  would otherwise be allowed to eat 10% of the disk.
- `GALLIUM_DRIVER=d3d12` plus an adapter name, so GL lands on the Nvidia GPU
  instead of software rendering.
- Tiny wrappers for `wsl.exe`, `explorer.exe`, `rundll32.exe` and `wslpath`,
  which is all `xdg-open` needs to reach Windows.

## Map

```text
flake.nix              the 20 lines
.tack/                 pins, lock and resolver
config/nvim/           init.lua, plugins via vim.pack
modules/
├── common.nix         locale, nix settings, shells, base packages
├── dev-tools.nix      compilers, LSPs, formatters, `how`
├── git.nix            wrapped, SSH-signed
├── jujutsu.nix        wrapped, SSH-signed
├── neovim.nix         wrapped nightly
├── helix.nix          wrapped
├── ghostty.nix        wrapped
├── git-hooks.nix      pre-commit checks
├── wsl.nix            see scar tissue
├── packages/          grimoire, dev-ai
├── profiles/          base, desktop
└── hosts/             zephyrus, heatwave-pro
```

## Someday

- Secrets via agenix or sops-nix
- Stable nixpkgs as the base, unstable only for the fast movers

[import-tree]: https://github.com/vic/import-tree
[flake-parts]: https://github.com/hercules-ci/flake-parts
[wrapper-modules]: https://github.com/BirdeeHub/nix-wrapper-modules
