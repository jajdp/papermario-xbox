# Cómo funciona

*(English: [HOW-IT-WORKS.md](HOW-IT-WORKS.md))*

## De quién es cada parte

El objetivo UWP —el punto de entrada de WinRT, la ventana, el backend que dibuja en una consola— es
del autor, en la rama `uwp-xbox` de [JRickey/PaperBoat](https://github.com/JRickey/PaperBoat). Leer esa rama es
cómo se aprende cómo funciona el port, y este repositorio no lo duplica.

Lo que faltaba, y lo que hay aquí, es el camino de esa rama a un paquete firmado en una consola, y el puñado de
comportamientos de la consola que parecen fallos de tu compilación y no lo son.

## El camino, guion por guion

| Guion | Qué hace |
|---|---|
| `preparar.ps1` | Trae la rama, sus dos submódulos y vcpkg, cada uno en un commit y sin su historia. Manda el submódulo de Torch a un repositorio que existe y aplica el parche |
| `compilar.ps1` | Carga el entorno de C++ de Visual Studio y compila el juego con clang-cl y Ninja: `PaperBoat.dll`, el juego entero en forma de biblioteca, y `paperboat.o2r`, los datos propios del port |
| `empaquetar.ps1` | Pone el nombre de tu certificado en el manifiesto del autor, compila el programa pequeño que carga esa biblioteca (`uwp\main.cpp`, del autor), y MSBuild lo empaqueta y lo firma todo |

Lo que comparten está en `comun.ps1`: dónde va cada cosa, cómo se encuentra Visual Studio y cómo deja cada paso su registro.

## El único cambio de código

El `uwp/CMakeLists.txt` del autor lista por nombre los mosaicos que entran en el paquete: seis.
Cualquier mosaico que añadas más allá de esos seis no se empaqueta, y nada te avisa: la consola
enseña un icono por defecto y ninguna pantalla de carga. El parche sustituye esa lista por lo que
haya en `Assets/`.

Son tres líneas. También son la diferencia entre un paquete que parece un juego y uno que parece
una carga lateral rota, que es por lo que es el cambio que merece publicarse.

## Lo que estorba al compilar

**El submódulo de Torch apunta a un repositorio que ya no existe.** Clonar la rama se para ahí; con el gestor de credenciales de Git ni
siquiera falla: abre un inicio de sesión de GitHub que nadie contesta. La dirección se cambia en la configuración del propio clon, y
**no** con `git submodule sync`, que vuelve a copiar encima la rota de `.gitmodules`.

**El archivo de clang-cl del proyecto aborta las pruebas de compilación del propio CMake.** Busca el compilador dentro de Visual Studio, y
CMake lo vuelve a leer en cada una de esas pruebas, aunque el compilador se haya dado en la orden. Como lo único que hace es decir cuál es
el compilador, los guiones se lo dan a CMake directamente y prescinden del archivo.

**`VCPKG_ROOT` puede apuntar a otro vcpkg.** El entorno de Visual Studio puede ponerla en su propia copia, que no es un clon de Git; el
proyecto intenta actualizarla con Git y se para con `Could not clone vcpkg`. Los guiones la ponen en la que han traído ellos.

**MSBuild rechaza las imágenes de más de 200 KB** (`APPX3207`). Es un límite de la Tienda, y lo comprueba un paso que se apaga con
`AppxPackageValidationEnabled=false`; los otros dos ajustes que se le parecen, `AppxValidateAppxManifest` y
`SkipAppxManifestValidation`, son comprobaciones distintas. Una consola en modo desarrollador no tiene ese límite.

## Lo que hace la consola y no hace un escritorio

- **No reemplaza un paquete por otro de la misma versión.** Cada ciclo necesita un número de
  versión nuevo, o instalas y ejecutas la compilación vieja creyendo que has probado la nueva.
- **La carpeta de datos de la app no existe hasta que la app ha corrido una vez.** Subir algo antes
  falla con «cannot find the path».
- **Los archivos subidos dentro de un `.zip` no se pueden leer.** Extraídos por el Device Portal
  quedan con permisos que el AppContainer no abre, y el juego se comporta como si los datos no
  estuvieran.
- **Sin usuario conectado, un paquete se instala y luego no hace nada.** Este se parece exactamente
  a un paquete roto.

## Cómo se verificó esto

El 2026-12-27 se siguió, desde una carpeta vacía, todo lo que [INSTALL.es.md](INSTALL.es.md) hace en el PC, con las órdenes de esa
página y en una ventana que solo conocía Windows, Git y Visual Studio:

- **Descargar, compilar, empaquetar y firmar.** 22 minutos en total, en un PC de 24 hilos que a la vez compilaba otros dos juegos.
  Repetir `preparar.ps1` no cambia nada, y un segundo paquete, con dos imágenes nuestras, también salió bien.
- **El paquete** lleva los mismos archivos que el que corrió en la consola, menos cinco imágenes nuestras que llevaba aquel. Las
  siete bibliotecas que no son del propio juego son idénticas, byte a byte.
- **Los datos del juego** salieron de la ROM con los mismos 60 825 recursos que el archivo que tiene esa consola.

**El paquete hecho ese día no se ha instalado en una consola.** El que corrió la intro allí, el 2026-10-02, se había compilado desde
el mismo commit con los guiones de entonces.
