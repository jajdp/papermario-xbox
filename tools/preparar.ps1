# Trae el juego y lo que necesita para compilarse, en las versiones con las que está probado, y le aplica el parche.
# Se puede repetir: lo que ya está se queda como está. No baja nada de Nintendo.
. (Join-Path $PSScriptRoot 'comun.ps1')
if (-not (Get-Command git -EA SilentlyContinue)) { throw 'Falta Git: https://git-scm.com/downloads/win' }
$env:GIT_TERMINAL_PROMPT = '0'             # si una dirección ya no existe, que falle en vez de pedir una contraseña

# Un repositorio en un commit concreto, sin su historia.
function Get-Arbol([string]$destino, [string]$url, [string]$commit) {
    & git init -q $destino
    & git -C $destino fetch -q --depth 1 $url $commit
    if ($LASTEXITCODE -eq 0) { & git -C $destino -c advice.detachedHead=false checkout -q $commit }
}

Invoke-Paso 'preparar-1-juego' { Get-Arbol $juego 'https://github.com/JRickey/PaperBoat' '2ab7705f2484b58e34a4c1b6325aaf5693995490' }
Invoke-Paso 'preparar-2-submodulos' {
    # Su .gitmodules manda Torch a JeodC/Torch-LH, que ya no existe; el mismo commit está en HarbourMasters/Torch.
    & git -C $juego config submodule.external/torch.url https://github.com/HarbourMasters/Torch
    & git -C $juego submodule update --init --recursive --depth 1
}
# El proyecto clona el vcpkg del día. Dejándolo ya puesto en su sitio usa este, el que se probó.
Invoke-Paso 'preparar-3-vcpkg' { Get-Arbol "$juego\vcpkg" 'https://github.com/microsoft/vcpkg' 'c748cb44f2a435fcf015c35225c9d5545fe0021c' }

if (Select-String -LiteralPath "$juego\uwp\CMakeLists.txt" -Pattern 'file(GLOB PKG_ASSETS' -SimpleMatch -Quiet) {
    Write-Host '== el parche ya estaba puesto' -ForegroundColor Cyan
} else {
    Invoke-Paso 'preparar-4-parche' { & git -C $juego apply --whitespace=nowarn (Join-Path $repo 'patches\01-package-all-tiles.patch') }
}
Write-Host "todo listo en $juego" -ForegroundColor Green
