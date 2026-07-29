param([Parameter(Mandatory=$true)][string]$Source)

$ucrt = "C:\msys64\ucrt64"
$env:Path = "$ucrt\bin;$env:Path"
$env:COB_CONFIG_DIR = "$ucrt\share\gnucobol\config"
$env:COB_COPY_DIR   = "$ucrt\share\gnucobol\copy"

$src  = Resolve-Path $Source
$dir  = Split-Path $src -Parent
$name = [System.IO.Path]::GetFileNameWithoutExtension($src)

Set-Location $dir
& "$ucrt\bin\cobc.exe" -x -o "$name.exe" "$($src.Path)"
if ($LASTEXITCODE -eq 0) {
    Write-Host "--- compilado: $name.exe ---" -ForegroundColor Green
    & ".\$name.exe"
} else {
    Write-Host "falhou na compilacao" -ForegroundColor Red
}
