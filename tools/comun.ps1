# Lo que comparten los demás guiones: las rutas, Visual Studio y cómo se cuenta cada paso. No se ejecuta solo.
#
# Todo va en una misma carpeta, la que contiene a este repositorio:
#
#   <raíz>\papermario-xbox\   este repositorio
#   <raíz>\game\              PaperBoat con sus submódulos: lo trae preparar.ps1
#   <raíz>\paquetes\          lo que se instala en la consola: lo deja empaquetar.ps1
#   <raíz>\registros\         todo lo que dice cada paso
$ErrorActionPreference = 'Stop'
(Get-Process -Id $PID).PriorityClass = 'BelowNormal'       # compila con todos los núcleos sin estorbar a lo demás

$repo      = Split-Path -Parent $PSScriptRoot
$raiz      = Split-Path -Parent $repo
$juego     = Join-Path $raiz 'game'
$nativo    = Join-Path $juego 'build-windows-uwp'          # la compilación del juego
$paquetes  = Join-Path $raiz 'paquetes'
$registros = Join-Path $raiz 'registros'
if ($raiz -match '\s') { throw "La carpeta «$raiz» lleva espacios, y varias herramientas no los admiten: usa otra, como C:\papermario." }

function Confirm-Ruta([string]$ruta, [string]$que) {
    if (-not (Test-Path -LiteralPath $ruta)) { throw "No está $ruta`n   $que" }
}

# --- Visual Studio 2022, con lo que hace falta -----------------------------------------------------------------------
$vswhere = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
Confirm-Ruta $vswhere 'Falta Visual Studio 2022.'
$piezas = [ordered]@{
    'Microsoft.VisualStudio.Component.VC.Tools.x86.x64' = 'Desktop development with C++'
    'Microsoft.VisualStudio.Component.VC.CMake.Project' = 'C++ CMake tools for Windows'
    'Microsoft.VisualStudio.Component.VC.Llvm.Clang'    = 'C++ Clang Compiler for Windows'
    'Microsoft.VisualStudio.ComponentGroup.UWP.Support' = 'Universal Windows Platform tools'
}
$vs = & $vswhere -latest -products '*' -version '[17.0,18.0)' -requires @($piezas.Keys) -property installationPath
if (-not $vs) {
    $faltan = @($piezas.Keys | Where-Object { -not (& $vswhere -products '*' -version '[17.0,18.0)' -requires $_ -property installationPath) })
    throw 'A Visual Studio 2022 le falta: ' + (@($faltan | ForEach-Object { "«$($piezas[$_])»" }) -join ', ') + '. Se añade con su instalador.'
}
$cmakeVs = "$vs\Common7\IDE\CommonExtensions\Microsoft\CMake"
$msbuild = "$vs\MSBuild\Current\Bin\amd64\MSBuild.exe"
# Los de Visual Studio, antes que cualquier otro CMake o Ninja que tenga el equipo.
$env:PATH = "$cmakeVs\CMake\bin;$cmakeVs\Ninja;$env:PATH"

# Ejecuta un paso guardando todo lo que dice en registros\<nombre>.log. Si falla, enseña lo que importa y se detiene.
# Sus variables empiezan todas por «paso»: la orden que recibe ve las de esta función antes que las de su propio guion.
function Invoke-Paso([string]$pasoNombre, [scriptblock]$pasoOrden) {
    New-Item -ItemType Directory -Force $registros | Out-Null
    $pasoRegistro = Join-Path $registros "$pasoNombre.log"
    Write-Host "== $pasoNombre" -ForegroundColor Cyan
    $pasoReloj = [Diagnostics.Stopwatch]::StartNew()
    $pasoAntes = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'     # para la PowerShell de Windows, un simple aviso por stderr es un error
    $global:LASTEXITCODE = 0
    $pasoSalida = New-Object IO.StreamWriter($pasoRegistro, $false, (New-Object Text.UTF8Encoding $false))
    try {
        & $pasoOrden *>&1 | ForEach-Object {
            $pasoSalida.WriteLine("$_")
            if ("$_" -match '^\[(\d+)/(\d+)\]') { Write-Host -NoNewline ("`r   {0} de {1} " -f $Matches[1], $Matches[2]) }
        }
        $pasoCodigo = $LASTEXITCODE
    } finally { $pasoSalida.Close(); $ErrorActionPreference = $pasoAntes }
    if ($pasoCodigo) {
        Write-Host ''
        $pasoMalas = @(Select-String -LiteralPath $pasoRegistro -Pattern '\berror\b|FAILED|undefined symbol|fatal:' | Select-Object -First 8)
        if ($pasoMalas) { $pasoMalas | ForEach-Object { Write-Host "   $($_.Line)" } }
        else { Get-Content -LiteralPath $pasoRegistro -Tail 12 | ForEach-Object { Write-Host "   $_" } }
        throw "$pasoNombre ha fallado (código $pasoCodigo). Entero, en $pasoRegistro"
    }
    Write-Host ("`r   bien, {0:N0} s           " -f $pasoReloj.Elapsed.TotalSeconds) -ForegroundColor Green
}
