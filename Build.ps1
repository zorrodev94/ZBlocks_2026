param([string]$Masm, [string]$Linker, [switch]$Run, [string]$DosBox)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
if (-not $Masm) {
    $cmd = Get-Command ml.exe -ErrorAction SilentlyContinue
    if ($cmd) { $Masm = $cmd.Source }
    else {
        $root = 'C:\Program Files\Microsoft Visual Studio'
        $Masm = Get-ChildItem $root -Filter ml.exe -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.FullName -like '*\Hostx64\x86\ml.exe' } |
            Sort-Object FullName -Descending | Select-Object -First 1 -ExpandProperty FullName
    }
}
if (-not $Masm -or -not (Test-Path $Masm)) { throw 'No se encontro ML.EXE. Usa -Masm con su ruta.' }
New-Item -ItemType Directory -Force Build | Out-Null
$modules = @('Main.asm','Infrastructure\Video.asm','Infrastructure\Font.asm','Infrastructure\Audio.asm','Core\Game.asm','Core\Shapes.asm','Presentation\Screen.asm','Presentation\StartScreen.asm')
foreach ($source in $modules) {
    $name = [IO.Path]::GetFileNameWithoutExtension($source)
    & $Masm /nologo /c /omf "/FoBuild\$name.obj" "/FlBuild\$name.lst" $source
    if ($LASTEXITCODE -ne 0) { throw "Error ensamblando $source" }
}
if (-not $Linker) { $Linker = Join-Path $PSScriptRoot 'Tools\JWlink.exe' }
if (-not (Test-Path $Linker)) { throw 'Copia JWlink.exe del laboratorio 01 a Tools, o usa -Linker.' }
$Linker = (Resolve-Path $Linker).Path
Push-Location Build
try {
    if (Test-Path ZBlocks.exe) { Remove-Item ZBlocks.exe }
    & $Linker format dos name ZBlocks.exe file Main.obj,Video.obj,Font.obj,Audio.obj,Game.obj,Shapes.obj,Screen.obj,StartScreen.obj
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path ZBlocks.exe)) { throw 'Error de enlace.' }
    Write-Host "ZBlocks.exe generado: $((Get-Item ZBlocks.exe).Length) bytes" -ForegroundColor Green
    if ($Run) {
        if (-not $DosBox) { $DosBox = "${env:ProgramFiles(x86)}\DOSBox-0.74-3\DOSBox.exe" }
        if (-not (Test-Path $DosBox)) { throw 'DOSBox no encontrado. Usa -DosBox con su ruta.' }
        & $DosBox -c 'mount c .' -c 'c:' -c 'ZBlocks.exe'
    }
} finally { Pop-Location }
