# LplWorld

The game of the Laplace project, as a cartridge. A world that existed before you, and remembers you.

LplWorld holds no engine code. The game is written as `.lplscene` documents under `game/`, the format
[LplPlugin](https://github.com/MasterLaplace/LplPlugin) defines in `pack/GamePack.hpp`. LplPlugin's
`lpl-bake` bakes each one into a `.lplpak`, a flat byte image that every runtime reads as it is: the
host server and client, the client and server profiles of
[LplKernel](https://github.com/MasterLaplace/LplKernel), and the site that boots the kernel in v86. The
game therefore has no build matrix of its own: only the engine is built per target.

## Building the cartridge

Requires [xmake](https://xmake.io) 3.1.1 or later and a C++23 compiler, which the engine's tool needs.

```sh
xmake f -y                  # fetches and builds lpl-bake from LplPlugin at the pinned commit
xmake build -y cartridge    # game/*.lplscene -> build/*.lplpak
xmake pack -y lplworld      # build/xpack/lplworld/lplworld.zip and lplworld.tar.gz
```

The `lplplugin-bake` package in `xmake.lua` builds `lpl-bake` from LplPlugin at one commit. That commit
is this repository's lock on the engine: moving the engine forward is changing that line. LplPlugin is
not a submodule: the game needs one tool of the engine, not its sources.

## What is here today

`game/lplworld.lplscene` is a copy of LplPlugin's `assets/games/worldview.lplscene` at commit 61fcd8f,
renamed. It describes a world recipe, what lives on it and how it looks. A cartridge cannot yet carry
components of its own, rules, scripts or assets: those are engine work in LplPlugin, which the first
playable version needs.

## Contributing

See the [shared contributing guide](https://github.com/MasterLaplace/.github/blob/main/.github/CONTRIBUTING.md).
