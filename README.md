# nixconf

My NixOS flake for three hosts.

| Host           | What it is                          |
| -------------- | ----------------------------------- |
| `zephyrus`     | ASUS G14 laptop, GNOME              |
| `zephyrus-wsl` | Personal WSL2 host on the G14       |
| `heatwave-pro` | Work box, NixOS inside WSL2         |

- Every `.nix` file under `modules/` is loaded automatically.
- Inputs are pinned in `.tack/` instead of `flake.lock`.
- Programs are configured with [wrapper-modules] instead of home-manager.

## Usage

```sh
nh os switch .     # rebuild the current host
tack update        # bump the pins
nix flake check    # formatting and lint checks
```

The wrapped editors run without cloning:

```sh
nix run github:jla2000/nixconf#helix
nix run github:jla2000/nixconf#neovim
```

[wrapper-modules]: https://github.com/BirdeeHub/nix-wrapper-modules
