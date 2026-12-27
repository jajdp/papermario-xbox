# Building and installing it

*(Español: [INSTALL.es.md](INSTALL.es.md))*

From an empty folder to the game on the console. Steps 2 to 6 were followed that way, with the commands on this page, before
publishing it. On a 24-thread PC they take about 22 minutes, and most of that needs nobody in front.

## 1. What the PC needs

| | |
|---|---|
| **Windows** | 10 or 11, 64-bit, and some 3 GB free on the drive you build on |
| **[Git](https://git-scm.com/downloads/win)** | Any recent version |
| **[Visual Studio 2022](https://visualstudio.microsoft.com/vs/older-downloads/)** | Community is enough, and free. In its installer: the **Desktop development with C++** workload, and under **Individual components** the two below |
| **Your own ROM** | *Paper Mario*, the American version, as a `.z64` file |

The two individual components, which its search box finds by name:

| Component | Identifier |
|---|---|
| C++ Clang Compiler for Windows | `Microsoft.VisualStudio.Component.VC.Llvm.Clang` |
| Universal Windows Platform tools | `Microsoft.VisualStudio.ComponentGroup.UWP.Support` |

If one of them is missing, the scripts stop at once and say which.

**Every command on this page goes in the same place:**

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From the folder made for this, `C:\papermario`.

## 2. Download everything

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. These lines make the folder, `C:\papermario`, and go into it.

```powershell
mkdir C:\papermario
cd C:\papermario
git clone https://github.com/jajdp/papermario-xbox
powershell -ExecutionPolicy Bypass -File papermario-xbox\tools\preparar.ps1
```

The folder can be another one, as long as its path is short and **has no spaces**.

`preparar.ps1` brings the author's UWP branch of PaperBoat and the libraries it is built with, each in the exact version this was
tested with, and applies the patch. Nothing of the game: that part is yours.

**It worked if** it ends with a green line, `todo listo en C:\papermario\game`. If it is cut halfway, run it again: what is
already there is left alone.

## 3. Build the game

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\papermario` (type `cd C:\papermario` first).

```powershell
powershell -ExecutionPolicy Bypass -File papermario-xbox\tools\compilar.ps1
```

This is the long one: about 20 minutes. It shows how far it has got, and it runs at low priority, so the PC stays usable.

**It worked if** the last line is `listo: C:\papermario\game\build-windows-uwp\PaperBoat.dll`. When a step fails it stops there,
shows the lines that matter and says which file in `C:\papermario\registros` has the rest.

## 4. The certificate

A console only installs signed packages, and the signature is yours. **Once and never again**, create a certificate:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
New-SelfSignedCertificate -Type Custom -Subject 'CN=My Xbox packages' -FriendlyName 'My Xbox packages' `
    -KeyUsage DigitalSignature -CertStoreLocation 'Cert:\CurrentUser\My' -NotAfter (Get-Date).AddYears(5) `
    -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
```

It stays in your Windows user, and the console does not need a copy.

## 5. The package

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\papermario` (type `cd C:\papermario` first).

```powershell
powershell -ExecutionPolicy Bypass -File papermario-xbox\tools\empaquetar.ps1 -Version 1.0.0.0
```

**It worked if** it ends with `listo: C:\papermario\paquetes\PaperBoat-UWP_1.0.0.0_x64.msixbundle`, some 11 MB. Next to it, it leaves
`Microsoft.VCLibs.x64.14.00.appx`, Microsoft's C++ libraries, which the console asks for. If you already had certificates of your
own it stops and lists them: pick one with `-Certificado 'CN=My Xbox packages'`.

The package carries the images the author gave it. To use your own, see [ASSETS.md](ASSETS.md).

## 6. The game's data

They come out of your ROM, on the PC, with the desktop version of the same game. Put the path of **your** ROM in the last line:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From `C:\papermario` (type `cd C:\papermario` first).

```powershell
curl.exe -L -o pc.zip https://github.com/HarbourMasters/PaperBoat/releases/download/1.0.2/Paperboat-Mulberry-Charlie-Win64.zip
Expand-Archive pc.zip pc
cd pc
.\Paperboat.exe 'D:\roms\Paper Mario (USA).z64'
```

A window opens and works for about half a minute. **It worked if** it asks `All files have been processed. Run PaperBoat?`: answer
**No**. The data are in `C:\papermario\pc\pm64.o2r`, 40 MB. ⚠ That file **is** the game: do not share it.

If it says that the file `is not a ROM or does not match supported ROMs`, yours is another version. The one it takes is this:

> **Where to type this:** in **PowerShell** — press the **Windows** key, type `powershell` and press **Enter** — in a
> **normal** window, not “as administrator”. From any folder.

```powershell
(Get-FileHash 'D:\roms\Paper Mario (USA).z64' -Algorithm SHA1).Hash -eq '3837F44CDA784B466C9A2D99DF70D77C322B97A0'
```

`True` means it is the right one.

## 7. Install it

The console has to be in **Developer Mode** ([how to turn it on](https://learn.microsoft.com/windows/uwp/xbox-apps/devkit-activation)),
**with a profile signed in**, and with its portal enabled: in **Dev Home**, on the **Home** tab, **Remote Access Settings**,
tick **Enable Xbox Device Portal** and set a user name and a password. Dev Home shows the address there.

1. On the PC, open that address in a browser: `https://`, the console's numbers and `:11443` at the end. The browser warns that
   the site is not trusted, because the certificate is the console's own: go on anyway, and type that user name and password.
2. On **Home**, under **My games & apps**, press **Add**.
3. Choose `C:\papermario\paquetes\PaperBoat-UWP_1.0.0.0_x64.msixbundle` and press **Next**.
4. As a dependency, choose `C:\papermario\paquetes\Microsoft.VCLibs.x64.14.00.appx`, and press **Start**.

**It worked if** **Paper Boat** shows up in that list.

## 8. Give it its data

1. On the console, open **Paper Boat** once. It says `No O2R files found. Generate one now?`: choose **No**, and it closes. That
   first run is what creates its folder.
2. In the portal, **File explorer** → **LocalAppData** → the folder that starts with `PaperBoat.UWP` → `LocalState` → `boat`.
   Choose `C:\papermario\pc\pm64.o2r` there and press **Upload**. ⚠ As it is, not inside a `.zip`: what the console unpacks by
   itself, the game cannot read.
3. Open it again.

**It worked if** the story starts, *way above the clouds*. With a controller, the **View** button opens the port's own menu: move
with the D-pad, **A** accepts and **B** goes back.

The author's instructions also give another place for that file, a USB drive in the console, as `E:\PaperBoat\pm64.o2r`: the game
looks there first. That way has not been tried here.

## 9. Update it, or remove it

**A new package**, with new images or because this recipe has changed: `git -C papermario-xbox pull`, then steps 2 (only its last
line), 3 and 5 again, with the version one higher each time — the console refuses a different package with the same number, and a lower
one. Install it on top: the saves, the settings and the data stay.

**Remove it from the console**: in Dev Home, on the game, the **View** button and **Uninstall**. ⚠ It takes everything with it,
**your saves** included: they are in `LocalState\boat`.

**From the PC**: delete `C:\papermario`, and the certificate if you do not use it for anything else: in `certmgr.msc`, under
**Personal**, and the copy Windows leaves under **Intermediate Certification Authorities**.

## When it goes wrong

| What you see | What it is |
|---|---|
| `A Visual Studio 2022 le falta: …` | That component is not installed: add it with the Visual Studio Installer |
| `preparar-1-juego` or `preparar-3-vcpkg` fails | There is no connection with GitHub, or it was cut. Run it again |
| The console rejects the package, or installs it and it is still the old one | The version did not go up: step 5 with a higher `-Version` |
| It opens and goes straight back to Dev Home | Nobody is signed in on the console: it happens after every restart. Sign in with the controller |
| `No O2R files found. Generate one now?` | `pm64.o2r` is missing from `LocalState\boat`, or it was uploaded inside a `.zip`: step 8 |
| After some five minutes alone on the title screen, it closes | A bug of the version this branch starts from, PaperBoat 1.0.1, when the intro plays a second time; it was fixed in 1.0.2. Press **Menu** (Start) before that |
| The sound breaks up | It has been seen in the log (`audio queue underran`), and there is no fix here |

What the game says about itself is in `LocalState\boat\logs\Paperboat.log`.
