# Dependencias

*(English: [DEPENDENCIES.md](DEPENDENCIES.md))*

## Lo que traen los guiones, y en qué versión

`preparar.ps1` trae cada cosa en ese commit exacto; las dos últimas las trae el CMake del propio juego, que ya tiene fijadas las suyas.

| | Versión |
|---|---|
| [JRickey/PaperBoat](https://github.com/JRickey/PaperBoat), rama **`uwp-xbox`** | commit `2ab7705f`, del 2026-09-19: PaperBoat 1.0.1 más el trabajo de UWP. CC0-1.0 |
| [JRickey/libultraship](https://github.com/JRickey/libultraship), su submódulo | commit `35e5439c`. MIT |
| [HarbourMasters/Torch](https://github.com/HarbourMasters/Torch), su otro submódulo | commit `106f4e30`. MIT. La rama lo pide en `JeodC/Torch-LH`, que ya no existe |
| [microsoft/vcpkg](https://github.com/microsoft/vcpkg) | commit `c748cb44`: de ahí salen zlib, bzip2, GLEW, libzip, nlohmann-json, tinyxml2 y spdlog |
| [worleydl/uwp-dep](https://github.com/worleydl/uwp-dep) | commit `0ec87d24`: SDL2, GLFW, libuwp, Mesa y `dxil.dll`, ya compilados |
| Dear ImGui, Prism, yaml-cpp y otros | los que piden libultraship y Torch |

## Lo que pones tú

| | |
|---|---|
| Visual Studio 2022 | Con **Desktop development with C++**, **C++ Clang Compiler for Windows** y **Universal Windows Platform tools**. Se usan su CMake, su Ninja y su MSBuild, aunque el PC tenga otros |
| Git | Cualquier versión reciente |
| PowerShell | La **5.1** que trae Windows. Las órdenes llevan `-ExecutionPolicy Bypass` porque un Windows tal como viene no ejecuta guiones |
| Tu propia ROM | La versión americana, SHA-1 `3837f44cda784b466c9a2d99df70d77c322b97a0` |
| [PaperBoat 1.0.2 para Windows](https://github.com/HarbourMasters/PaperBoat/releases/tag/1.0.2) | Solo para sacar los datos del juego de la ROM. El archivo que hace es el que lee la consola, aunque la rama sea de la 1.0.1 |
| Una Xbox | En **modo desarrollador**, con un usuario con la sesión iniciada |
