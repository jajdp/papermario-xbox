# Dependencies

*(Español: [DEPENDENCIES.es.md](DEPENDENCIES.es.md))*

## What the scripts bring, and in which version

`preparar.ps1` fetches each one at that exact commit; the last two are fetched by the game's own CMake, which already has theirs fixed.

| | Version |
|---|---|
| [JRickey/PaperBoat](https://github.com/JRickey/PaperBoat), branch **`uwp-xbox`** | commit `2ab7705f`, of 2026-09-19: PaperBoat 1.0.1 plus the UWP work. CC0-1.0 |
| [JRickey/libultraship](https://github.com/JRickey/libultraship), its submodule | commit `35e5439c`. MIT |
| [HarbourMasters/Torch](https://github.com/HarbourMasters/Torch), its other submodule | commit `106f4e30`. MIT. The branch asks for it in `JeodC/Torch-LH`, which no longer exists |
| [microsoft/vcpkg](https://github.com/microsoft/vcpkg) | commit `c748cb44`: from there come zlib, bzip2, GLEW, libzip, nlohmann-json, tinyxml2 and spdlog |
| [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep) | commit `0ec87d24`: SDL2, GLFW, libuwp, Mesa and `dxil.dll`, already built |
| Dear ImGui, Prism, yaml-cpp and others | the ones libultraship and Torch ask for |

## What you put

| | |
|---|---|
| Visual Studio 2022 | With **Desktop development with C++**, **C++ Clang Compiler for Windows** and **Universal Windows Platform tools**. Its CMake, its Ninja and its MSBuild are the ones used, even if the PC has others |
| Git | Any recent version |
| PowerShell | The **5.1** that Windows ships. The commands carry `-ExecutionPolicy Bypass` because a Windows as it comes does not run scripts |
| Your own ROM | The American version, SHA-1 `3837f44cda784b466c9a2d99df70d77c322b97a0` |
| [PaperBoat 1.0.2 for Windows](https://github.com/HarbourMasters/PaperBoat/releases/tag/1.0.2) | Only to get the game's data out of the ROM. The archive it makes is the one the console reads, although the branch is of 1.0.1 |
| An Xbox | In **Developer Mode**, with a user signed in |
