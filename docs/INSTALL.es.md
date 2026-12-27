# Compilarlo e instalarlo

*(English: [INSTALL.md](INSTALL.md))*

De una carpeta vacía al juego en la consola. Los pasos del 2 al 6 se siguieron así, con las órdenes de esta página, antes de
publicarla. En un PC de 24 hilos tardan unos 22 minutos, casi todos sin nadie delante.

## 1. Qué hace falta en el PC

| | |
|---|---|
| **Windows** | 10 u 11, de 64 bits, y unos 3 GB libres en el disco donde se compile |
| **[Git](https://git-scm.com/downloads/win)** | Cualquier versión reciente |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Basta la Community, que es gratuita. En su instalador: la carga de trabajo **Desktop development with C++** (Desarrollo para el escritorio con C++) y, en **Componentes individuales**, los dos de abajo |
| **Tu propia ROM** | *Paper Mario*, la versión americana, en un archivo `.z64` |

Los dos componentes individuales, que su buscador encuentra por el nombre:

| Componente | Identificador |
|---|---|
| C++ Clang Compiler for Windows | `Microsoft.VisualStudio.Component.VC.Llvm.Clang` |
| Universal Windows Platform tools | `Microsoft.VisualStudio.ComponentGroup.UWP.Support` |

Si falta alguno, los guiones se paran al momento y dicen cuál.

**Todas las órdenes de esta página van en el mismo sitio:**

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde la carpeta hecha para esto, `C:\papermario`.

## 2. Descargarlo todo

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Estas líneas hacen la carpeta, `C:\papermario`, y entran en ella.

```powershell
mkdir C:\papermario
cd C:\papermario
git clone https://github.com/jajdp/papermario-xbox
powershell -ExecutionPolicy Bypass -File papermario-xbox\tools\preparar.ps1
```

La carpeta puede ser otra, con tal de que su ruta sea corta y **no lleve espacios**.

`preparar.ps1` trae la rama UWP de PaperBoat que hizo su autor y las bibliotecas con las que se compila, cada una en la versión
exacta con la que esto se probó, y aplica el parche. Nada del juego: esa parte la pones tú.

**Ha ido bien si** termina con una línea verde, `todo listo en C:\papermario\game`. Si se corta a medias, ejecútalo otra vez: lo que
ya está se queda como está.

## 3. Compilar el juego

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde `C:\papermario` (escribe antes `cd C:\papermario`).

```powershell
powershell -ExecutionPolicy Bypass -File papermario-xbox\tools\compilar.ps1
```

Es el paso largo: unos 20 minutos. Va diciendo por dónde va, y corre con prioridad baja, así que el PC se puede seguir usando.

**Ha ido bien si** la última línea es `listo: C:\papermario\game\build-windows-uwp\PaperBoat.dll`. Si un paso falla, se para ahí,
enseña las líneas que importan y dice en qué archivo de `C:\papermario\registros` está el resto.

## 4. El certificado

La consola solo instala paquetes firmados, y la firma es tuya. **Una vez y nunca más**, crea un certificado:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde cualquier carpeta.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

Se queda en tu usuario de Windows, y la consola no necesita copia.

## 5. El paquete

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde `C:\papermario` (escribe antes `cd C:\papermario`).

```powershell
powershell -ExecutionPolicy Bypass -File papermario-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**Ha ido bien si** termina con `listo: C:\papermario\paquetes\PaperBoat-UWP_1.0.0.0_x64.msixbundle`, de unos 11 MB. Al lado deja
`Microsoft.VCLibs.x64.14.00.appx`, las bibliotecas de C++ de Microsoft, que la consola pide. Si ya tenías certificados tuyos, se para y
los enseña: elige uno con `-Certificado 'CN=My Xbox packages'`.

El paquete lleva las imágenes que le puso su autor. Para usar las tuyas, [ASSETS.es.md](ASSETS.es.md).

## 6. Los datos del juego

Salen de tu ROM, en el PC, con la versión de escritorio del mismo juego. En la última línea va la ruta de **tu** ROM:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde `C:\papermario` (escribe antes `cd C:\papermario`).

```powershell
curl.exe -L -o pc.zip https://github.com/HarbourMasters/PaperBoat/releases/download/1.0.2/Paperboat-Mulberry-Charlie-Win64.zip
Expand-Archive pc.zip pc
cd pc
.\Paperboat.exe 'D:\roms\Paper Mario (USA).z64'
```

Se abre una ventana y trabaja como medio minuto. **Ha ido bien si** pregunta `All files have been processed. Run PaperBoat?`: responde
**No**. Los datos están en `C:\papermario\pc\pm64.o2r`, 40 MB. ⚠ Ese archivo **es** el juego: no lo compartas.

Si dice que el archivo `is not a ROM or does not match supported ROMs`, la tuya es de otra versión. La que vale es esta:

> **Dónde se escribe:** en **PowerShell** —pulsa la tecla **Windows**, escribe `powershell` y pulsa **Enter**—, en una ventana
> **normal**, sin «ejecutar como administrador». Desde cualquier carpeta.

```powershell
(Get-FileHash 'D:\roms\Paper Mario (USA).z64' -Algorithm SHA1).Hash -eq '3837F44CDA784B466C9A2D99DF70D77C322B97A0'
```

`True` quiere decir que es la buena.

## 7. Instalarlo

La consola tiene que estar en **modo desarrollador** ([cómo se activa](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**con un perfil iniciado** y con su portal encendido: en **Dev Home**, pestaña **Home**, **Remote Access Settings**, marca **Enable Xbox
Device Portal** y pon un usuario y una contraseña. Dev Home enseña ahí la dirección.

1. En el PC, abre esa dirección en un navegador: `https://`, los números de la consola y `:11443` al final. El navegador avisa de que el
   sitio no es de confianza, porque el certificado es el de la propia consola: sigue adelante, y escribe ese usuario y esa contraseña.
2. En **Home**, bajo **My games & apps**, pulsa **Add**.
3. Elige `C:\papermario\paquetes\PaperBoat-UWP_1.0.0.0_x64.msixbundle` y pulsa **Next**.
4. Como dependencia, elige `C:\papermario\paquetes\Microsoft.VCLibs.x64.14.00.appx`, y pulsa **Start**.

**Ha ido bien si** **Paper Boat** aparece en esa lista.

## 8. Darle sus datos

1. En la consola, abre **Paper Boat** una vez. Dice `No O2R files found. Generate one now?`: elige **No**, y se cierra. Esa primera vez
   es la que crea su carpeta.
2. En el portal, **File explorer** → **LocalAppData** → la carpeta que empieza por `PaperBoat.UWP` → `LocalState` → `boat`. Elige ahí
   `C:\papermario\pc\pm64.o2r` y pulsa **Upload**. ⚠ Tal cual, no dentro de un `.zip`: lo que la consola descomprime por su cuenta, el
   juego no lo puede leer.
3. Ábrelo otra vez.

**Ha ido bien si** empieza la historia, *way above the clouds*. Con el mando, el botón **View** abre el menú del propio port: se mueve con
la cruceta, **A** acepta y **B** vuelve.

Las instrucciones del autor dan otro sitio para ese archivo, un disco USB puesto en la consola, como `E:\PaperBoat\pm64.o2r`: el juego
mira ahí primero. Por esa vía no se ha probado aquí.

## 9. Actualizarlo o quitarlo

**Un paquete nuevo**, con otras imágenes o porque esta receta ha cambiado: `git -C papermario-xbox pull`, y otra vez los pasos 2 (solo su
última línea), 3 y 5, con la versión un número más alta cada vez: la consola no acepta otro paquete con el mismo número, ni uno más bajo.
Se instala encima: las partidas, los ajustes y los datos se quedan.

**Quitarlo de la consola**: en Dev Home, sobre el juego, el botón **View** y **Uninstall**. ⚠ Se lo lleva todo, **también tus
partidas**: están en `LocalState\boat`.

**Quitarlo del PC**: borra `C:\papermario`, y el certificado si no lo usas para nada más: en `certmgr.msc`, en **Personal**, y la copia que
Windows deja en **Entidades de certificación intermedias**.

## Si algo falla

| Qué se ve | Qué es |
|---|---|
| `A Visual Studio 2022 le falta: …` | Ese componente no está instalado: se añade con el instalador de Visual Studio |
| Falla `preparar-1-juego` o `preparar-3-vcpkg` | No hay conexión con GitHub, o se cortó. Ejecútalo otra vez |
| La consola rechaza el paquete, o lo instala y sigue siendo el de antes | La versión no ha subido: el paso 5 con un `-Version` más alto |
| Se abre y vuelve al momento a Dev Home | No hay nadie con la sesión iniciada en la consola: pasa después de cada reinicio. Inicia sesión con el mando |
| `No O2R files found. Generate one now?` | Falta `pm64.o2r` en `LocalState\boat`, o se subió dentro de un `.zip`: el paso 8 |
| Tras unos cinco minutos solo en la pantalla del título, se cierra | Es un fallo de la versión de la que parte esta rama, PaperBoat 1.0.1, al repetirse la introducción; se corrigió en la 1.0.2. Pulsa **Menu** (Start) antes |
| El sonido se corta | Se ha visto en su registro (`audio queue underran`), y aquí no hay arreglo |

Lo que el juego cuenta de sí mismo está en `LocalState\boat\logs\Paperboat.log`.
