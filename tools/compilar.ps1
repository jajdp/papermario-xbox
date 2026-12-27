# Compila el juego para la consola: game\build-windows-uwp\PaperBoat.dll
# Si se corta, o si cambias algo del juego, se repite y sigue por donde iba.
. (Join-Path $PSScriptRoot 'comun.ps1')
Confirm-Ruta "$juego\external\torch\CMakeLists.txt" 'Falta el juego o uno de sus submódulos: ejecuta preparar.ps1.'

# El entorno de C++ para x64.
& cmd.exe /c "`"$vs\VC\Auxiliary\Build\vcvarsall.bat`" x64 >nul 2>&1 && set" | ForEach-Object {
    if ($_ -match '^([^=]+)=(.*)$') { Set-Item -Path "Env:$($Matches[1])" -Value $Matches[2] -EA SilentlyContinue }
}
if (-not $env:VCToolsInstallDir) { throw 'Visual Studio no ha dejado su entorno de C++ (vcvarsall.bat x64).' }
# VCPKG_ROOT puede venir apuntando al vcpkg de Visual Studio, que no es un clon de Git, y el proyecto lo rechaza:
# «Could not clone vcpkg».
$env:VCPKG_ROOT = "$juego\vcpkg"
$clang = "$vs\VC\Tools\Llvm\x64\bin\clang-cl.exe" -replace '\\', '/'

Invoke-Paso 'compilar-1-configurar' {
    & cmake -S $juego -B $nativo -G Ninja "-DCMAKE_C_COMPILER=$clang" "-DCMAKE_CXX_COMPILER=$clang" `
        -DPAPERBOAT_UWP=ON -DCMAKE_BUILD_TYPE=Release
}
Invoke-Paso 'compilar-2-juego' { & cmake --build $nativo }
$dll = Join-Path $nativo 'PaperBoat.dll'
Confirm-Ruta $dll 'La compilación no ha dejado la biblioteca del juego.'
Write-Host ('listo: {0}  ({1:N1} MB)' -f $dll, ((Get-Item -LiteralPath $dll).Length / 1MB)) -ForegroundColor Green
