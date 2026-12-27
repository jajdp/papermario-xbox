# Paper Mario en la Xbox — empaquetar el port UWP

**El port UWP de este juego es del autor, no nuestro.** [JRickey/PaperBoat](https://github.com/JRickey/PaperBoat)
lo lleva en su rama `uwp-xbox`, y funciona. Lo que faltaba era todo lo que va entre esa rama y un
paquete instalado en una consola: cómo compilarlo, cómo meter los mosaicos, cómo firmarlo y qué
hace la consola que un escritorio no hace nunca.

Eso es este repositorio: publicar la mitad que es nuestra y decir claramente que la otra no lo
es.

*(English: [README.md](README.md))*

No es una teoría: corrió la intro con DirectX 11 en una Xbox Series X el 2026-10-02, con el archivo o2r de la versión de escritorio en su carpeta de datos.

**Para compilarlo e instalarlo: [docs/INSTALL.es.md](docs/INSTALL.es.md)**, de una carpeta vacía al juego en la consola.

## En qué consola se probó

**En una Xbox Series X**, en modo desarrollador. Las dos consolas en las que se construyó y se probó esto
son Series X, así que es el único hardware al que se refiere cualquier cosa que se afirme aquí.

**En una Series S no se ha probado nunca, ni una vez.** Es otra máquina: menos memoria disponible para un
juego y una GPU más floja. Puede que funcione en una, puede que vaya más despacio, o puede que no
arranque; nada de aquí se ha medido en ella. Si lo ejecutas en una Series S, lo que obtengas no es lo que
dice este README, y ninguna de las cifras de aquí es una promesa sobre esa consola.

## Qué hay aquí

| | |
|---|---|
| `tools/` | Tres guiones que van de una carpeta vacía a un paquete firmado: descargan, compilan y empaquetan, con todo en la versión exacta con la que esto se probó |
| `patches/01-package-all-tiles.patch` | Nuestro único cambio al CMake del autor: la lista de mosaicos era un conjunto fijo de seis nombres, y pasa a ser la carpeta `Assets/` entera, para que ningún mosaico se quede fuera del paquete en silencio |
| `docs/` | [El paso a paso](docs/INSTALL.es.md), [cómo funciona](docs/HOW-IT-WORKS.es.md), [las versiones exactas](docs/DEPENDENCIES.es.md) y [las imágenes del paquete](docs/ASSETS.es.md), en inglés y español |

## Qué **no** hay aquí

Ni ROM, ni archivo `.o2r`, ni binario compilado, ni paquete, y **ningún código del autor** más allá de las
seis líneas de contexto que necesita el parche. Tampoco arte, ni certificado de firma.

## Qué hace falta antes

| | |
|---|---|
| Un PC | Con Windows 10 u 11, Git y Visual Studio 2022. [INSTALL.es.md](docs/INSTALL.es.md) dice qué partes de él |
| Tu propia ROM | *Paper Mario*, la versión americana. Los datos del juego salen de ella, en tu PC |
| Una Xbox | En modo desarrollador |

## Qué hubo que resolver

Esto es lo que costó tiempo, y nada de ello está en el README del autor. Los guiones ya se ocupan de todo:

| | Síntoma | Arreglo |
|---|---|---|
| 1 | El submódulo de Torch apunta a un repositorio que ya no existe, y clonar la rama se para ahí | El mismo commit está en HarbourMasters/Torch: la dirección se cambia en la configuración del propio clon. **No** con `git submodule sync`, que vuelve a copiar encima la rota |
| 2 | El archivo de clang-cl del proyecto solo busca el compilador dentro de Visual Studio, y aborta las pruebas de compilación del propio CMake | A CMake se le da el compilador directamente, sin ese archivo: decirlo es lo único que hace |
| 3 | `Could not clone vcpkg`, con vcpkg ahí mismo | El entorno de Visual Studio puede dejar `VCPKG_ROOT` apuntando a su propia copia, que no es un clon de Git, y el proyecto la rechaza. Se le pone la de dentro de la carpeta del juego |
| 4 | El proyecto compila con el vcpkg que haya ese día | Se le da el que se probó |
| 5 | Al empaquetar se para con `APPX3207` si una imagen pasa de 200 KB | Es una regla de la Tienda, y la consola no la tiene: esa comprobación se apaga |

## Un fallo con el que te puedes topar

**Si se deja solo en la pantalla del título, se cierra a los cinco minutos o así**, cuando la introducción se repite. Es un fallo de
PaperBoat 1.0.1, la versión de la que parte la rama del autor; la versión de PC lo corrigió en la 1.0.2 y, al 2026-12-27, la rama no ha
recogido ese arreglo. Pulsa **Menu** (Start) antes de que pase y no afecta al juego.

## Créditos y licencia

**Casi nada de lo que hace funcionar esto es nuestro.** Este repositorio es una receta que junta trabajo de otros; sin cualquiera de estas piezas no habría port.

| Qué hace | De quién es | Licencia |
|---|---|---|
| **[PaperBoat, rama `uwp-xbox`](https://github.com/JRickey/PaperBoat)** — **todo el trabajo de UWP**: el arranque, la ventana, el dibujo en la consola | **JRickey** | CC0-1.0 |
| **[PaperBoat](https://github.com/HarbourMasters/PaperBoat)** — el port de *Paper Mario* a PC del que parte | **HarbourMasters**: Bass3l, JeodC, KiritoDv y Caladius | CC0-1.0 |
| **[papermario](https://github.com/pmret/papermario)** y **[papermario-dx](https://github.com/bates64/papermario-dx)** — la decompilación que hay debajo | los equipos de **pmret** y de **Paper Mario DX** | ninguna declarada |
| **[libultraship](https://github.com/Kenix3/libultraship)** — lo que hace de Nintendo 64: gráficos, sonido y mandos | **Kenix3** y colaboradores, en el fork de **JRickey** para la consola | MIT |
| **[Torch](https://github.com/HarbourMasters/Torch)** — convierte la ROM en el archivo que lee el juego | **Lywx** y colaboradores | MIT |
| **[uwp-dep](https://github.com/worleydl/uwp-dep)** — SDL2, GLFW, libuwp y Mesa, hechas para UWP | las reúne **Daniel Worley**; Mesa para UWP, de **aerisarn** | cada una la suya: zlib, zlib, zlib y MIT. Lleva además `dxil.dll`, de Microsoft, con las condiciones de Microsoft |
| **[Montserrat](https://github.com/JulietaUla/Montserrat)**, **[Inconsolata](https://github.com/cyrealtype/Inconsolata)** y **[Press Start 2P](https://github.com/codeman38/PressStart2P)** — letras del menú del port | sus autores | SIL OFL 1.1 |
| **Fipps** — otra de sus letras | **Stefanie Koerner** (pheist) | su archivo dice «all rights reserved» |
| **Las bibliotecas con las que se compila el juego** — Dear ImGui, spdlog, fmt, nlohmann-json, libzip, zlib, bzip2, tinyxml2, yaml-cpp, GLEW, Monocypher, dr_libs, stb, thread-pool y Prism | sus autores | MIT, BSD, zlib o dominio público; el texto de cada una viene con ella al descargarla |

**La receta de empaquetado, los guiones y esta documentación** son de **Recompilaciones**, bajo la [licencia MIT](LICENSE).

*Paper Mario* es © Nintendo. Este proyecto no está afiliado con ellos, ni con Microsoft, ni con los
autores de los proyectos de arriba, y no distribuye nada que les pertenezca: ver
[`NOTICE.es.md`](NOTICE.es.md). Los titulares de derechos pueden escribir a **jajdpmail@gmail.com**.
