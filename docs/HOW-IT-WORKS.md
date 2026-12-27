# How it works

*(Español: [HOW-IT-WORKS.es.md](HOW-IT-WORKS.es.md))*

## Whose work is whose

The UWP target — the WinRT entry point, the window, the backend that draws on a console — is the
author's, on the `uwp-xbox` branch of [JRickey/PaperBoat](https://github.com/JRickey/PaperBoat). Reading that
branch is how you learn how the port works, and this repository does not duplicate it.

What was missing, and what is here, is the path from that branch to a signed package sitting on a
console, and the handful of console behaviours that look like bugs in your build and are not.

## The path, script by script

| Script | What it does |
|---|---|
| `preparar.ps1` | Fetches the branch, its two submodules and vcpkg, each at one commit and without its history. It points the Torch submodule at a repository that exists, and applies the patch |
| `compilar.ps1` | Loads Visual Studio's C++ environment and builds the game with clang-cl and Ninja: `PaperBoat.dll`, the whole game as a library, and `paperboat.o2r`, the port's own data |
| `empaquetar.ps1` | Puts your certificate's name in the author's manifest, builds the small program that loads that library (`uwp\main.cpp`, the author's), and MSBuild packs and signs everything |

What they share is in `comun.ps1`: where each thing goes, how Visual Studio is found, and how each step leaves its log.

## The one code change

The author's `uwp/CMakeLists.txt` lists the tiles that go into the package by name — six of them.
Any tile you add beyond those six is not packaged, and nothing warns you: the console just shows a
default icon and no splash screen. The patch replaces that list with whatever `Assets/` has.

It is three lines. It is also the difference between a package that looks like a game and one that
looks like a broken sideload, which is why it is the one change worth publishing.

## What gets in the way when building

**The Torch submodule points at a repository that no longer exists.** Cloning the branch stops there; with Git Credential Manager
it does not even fail, it opens a GitHub sign-in that nobody answers. The address is changed in the clone's own configuration —
and **not** with `git submodule sync`, which copies the broken one from `.gitmodules` back over it.

**The project's toolchain file for clang-cl aborts CMake's own compiler tests.** It looks for the compiler inside Visual Studio,
and CMake reads it again in each of those tests, even if the compiler was given on the command line. As the only thing it does is
set the compiler, the scripts give it to CMake directly and leave the file out.

**`VCPKG_ROOT` can point at the wrong vcpkg.** Visual Studio's environment may set it to its own copy, which is not a Git clone;
the project tries to update it with Git and stops with `Could not clone vcpkg`. The scripts set it to the one they fetched.

**MSBuild rejects images over 200 KB** (`APPX3207`). It is a limit of the Store, checked by a step that
`AppxPackageValidationEnabled=false` turns off; the other two switches that look like it, `AppxValidateAppxManifest` and
`SkipAppxManifestValidation`, are different checks. A console in Developer Mode does not have that limit.

## What the console does that a desktop does not

- **It will not replace a package with another of the same version.** Every cycle needs a new
  version number, or you install and run the old build while believing you tested the new one.
- **The app's data folder does not exist until the app has run once.** Uploading before that fails
  with "cannot find the path".
- **Files uploaded inside a `.zip` are unreadable.** Unpacked by the Device Portal they end up with
  permissions the AppContainer cannot open, and the game behaves as if the data were not there.
- **With no user signed in, a package installs and then does nothing.** This one looks exactly like
  a broken package.

## How this was verified

On 2026-12-27, everything in [INSTALL.md](INSTALL.md) that happens on the PC was followed from an empty folder, with the commands on
that page and in a window that only knew Windows, Git and Visual Studio:

- **Downloading, building, packaging and signing.** 22 minutes in all, on a 24-thread PC that was building two other games at the
  same time. Running `preparar.ps1` again changes nothing, and a second package with two images of our own came out right too.
- **The package** has the same files as the one that ran on the console, except for five images of ours that one carried. The
  seven libraries that are not the game's own are identical, byte for byte.
- **The game's data** came out of the ROM with the same 60,825 resources as the file that console has.

**The package made that day has not been installed on a console.** The one that ran the intro there, on 2026-10-02, had been built
from the same commit with the scripts of that time.
