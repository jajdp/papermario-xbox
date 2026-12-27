# Paper Mario on Xbox — packaging the UWP port

**The UWP port of this game is the author's, not ours.** [JRickey/PaperBoat](https://github.com/JRickey/PaperBoat)
carries it on its `uwp-xbox` branch, and it works. What was missing was everything between that
branch and a package installed on a console: how to build it, how to get the tiles in, how to sign
it, and what the console does that a desktop never does.

That is what this repository is: publish the half that is ours, and say plainly that the other
half is not.

*(Español: [README.es.md](README.es.md))*

It is not a theory: it ran the intro with DirectX 11 on an Xbox Series X on 2026-10-02, with the o2r archive from the desktop build in its data folder.

**To build it and install it: [docs/INSTALL.md](docs/INSTALL.md)**, from an empty folder to the game on the console.

## Which console this was tested on

**An Xbox Series X**, in Developer Mode. Both of the consoles this was built and tested on are Series X,
so that is the only hardware anything claimed here covers.

**A Series S has never been tried — not once.** It is a different machine: less memory available to a
game and a weaker GPU. This may work on one, it may run slower, or it may not start at all; nothing here
has been measured on it. If you run it on a Series S, what you get is not what this README reports, and
none of the numbers here are a promise about that console.

## What is here

| | |
|---|---|
| `tools/` | Three scripts that go from an empty folder to a signed package: they download, build and package, with everything in the exact version this was tested with |
| `patches/01-package-all-tiles.patch` | Our one change to the author's CMake: the tile list was a fixed set of six filenames, and it becomes the whole `Assets/` folder, so no tile can silently stay out of the package |
| `docs/` | [The step-by-step](docs/INSTALL.md), [how it works](docs/HOW-IT-WORKS.md), [the exact versions](docs/DEPENDENCIES.md) and [the package's images](docs/ASSETS.md), in English and Spanish |

## What is **not** here

No ROM, no `.o2r` archive, no built binary, no package, and **no code of the author's** beyond the
six context lines the patch needs. No artwork either, and no signing certificate.

## What you need first

| | |
|---|---|
| A PC | With Windows 10 or 11, Git and Visual Studio 2022. [INSTALL.md](docs/INSTALL.md) says which parts of it |
| Your own ROM | *Paper Mario*, the American version. The game's data come out of it, on your PC |
| An Xbox | In Developer Mode |

## What it had to solve

These are the things that cost time, and none of them is in the author's README. The scripts already deal with all of them:

| | Symptom | Fix |
|---|---|---|
| 1 | The Torch submodule points at a repository that no longer exists, and cloning the branch stops there | The same commit is in HarbourMasters/Torch: the address is changed in the clone's own configuration. **Not** with `git submodule sync`, which copies the broken one back over it |
| 2 | The project's clang-cl toolchain file only looks for the compiler inside Visual Studio, and it aborts CMake's own compiler tests | CMake is given the compiler directly, without that file: setting it is the only thing the file does |
| 3 | `Could not clone vcpkg`, with vcpkg right there | Visual Studio's environment can leave `VCPKG_ROOT` pointing at its own copy, which is not a Git clone, and the project rejects it. It is set to the one inside the game's folder |
| 4 | The project builds with whatever vcpkg is that day | It is given the one this was tested with |
| 5 | Packaging stops with `APPX3207` when an image is larger than 200 KB | It is a rule of the Store, and the console does not have it: that check is turned off |

## A bug you may run into

**Left alone on the title screen, it closes after some five minutes**, when the intro plays a second time. It is a bug of PaperBoat
1.0.1, the version the author's branch starts from; the PC version fixed it in 1.0.2, and as of 2026-12-27 the branch has not taken
that fix. Press **Menu** (Start) before it happens and it does not affect the game.

## Credits and license

**Almost none of what makes this work is ours.** This repository is a recipe that glues together other people's work; without any one of these pieces there would be no port at all.

| What it does | Who made it | License |
|---|---|---|
| **[PaperBoat, `uwp-xbox` branch](https://github.com/JRickey/PaperBoat)** — **all of the UWP work**: the entry point, the window, the drawing on the console | **JRickey** | CC0-1.0 |
| **[PaperBoat](https://github.com/HarbourMasters/PaperBoat)** — the *Paper Mario* PC port it starts from | **HarbourMasters**: Bass3l, JeodC, KiritoDv and Caladius | CC0-1.0 |
| **[papermario](https://github.com/pmret/papermario)** and **[papermario-dx](https://github.com/bates64/papermario-dx)** — the decompilation underneath | the **pmret** and **Paper Mario DX** teams | none declared |
| **[libultraship](https://github.com/Kenix3/libultraship)** — what replaces the Nintendo 64: graphics, sound and controllers | **Kenix3** and contributors, in **JRickey**'s fork for the console | MIT |
| **[Torch](https://github.com/HarbourMasters/Torch)** — turns the ROM into the archive the game reads | **Lywx** and contributors | MIT |
| **[uwp-dep](https://github.com/worleydl/uwp-dep)** — SDL2, GLFW, libuwp and Mesa, built for UWP | put together by **Daniel Worley**; Mesa for UWP, by **aerisarn** | each its own: zlib, zlib, zlib and MIT. It also carries Microsoft's `dxil.dll`, under Microsoft's terms |
| **[Montserrat](https://github.com/JulietaUla/Montserrat)**, **[Inconsolata](https://github.com/cyrealtype/Inconsolata)** and **[Press Start 2P](https://github.com/codeman38/PressStart2P)** — typefaces of the port's menu | their authors | SIL OFL 1.1 |
| **Fipps** — another of its typefaces | **Stefanie Koerner** (pheist) | its file says "all rights reserved" |
| **The libraries the game is built with** — Dear ImGui, spdlog, fmt, nlohmann-json, libzip, zlib, bzip2, tinyxml2, yaml-cpp, GLEW, Monocypher, dr_libs, stb, thread-pool and Prism | their authors | MIT, BSD, zlib or public domain; the text of each one comes with it when it is downloaded |

**The packaging recipe, the scripts and this documentation** are by **Recompilaciones**, under the [MIT License](LICENSE).

*Paper Mario* is © Nintendo. This project is not affiliated with them, with Microsoft or with the
authors of the projects above, and it distributes nothing that belongs to them — see
[`NOTICE.md`](NOTICE.md). Rights holders can write to **jajdpmail@gmail.com**.
