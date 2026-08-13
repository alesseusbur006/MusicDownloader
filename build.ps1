# ─────────────────────────────────────────────────────────────────────────────
#  build.ps1 — one-click build of Audio Studio Pro + Windows installer
#  Usage:  powershell -ExecutionPolicy Bypass -File build.ps1
# ─────────────────────────────────────────────────────────────────────────────
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Definition

Write-Host "==> Publish self-contained single-file (win-x64, Release)" -ForegroundColor Cyan
dotnet publish "$root\src\AudioStudioPro\AudioStudioPro.csproj" -c Release -o "$root\publish"
if ($LASTEXITCODE -ne 0) { throw "dotnet publish failed" }

# Locate the Inno Setup compiler.
$iscc = $null
foreach ($p in @(
    "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
    "${env:ProgramFiles}\Inno Setup 6\ISCC.exe")) {
    if (Test-Path $p) { $iscc = $p; break }
}

if (-not $iscc) {
    Write-Host "Inno Setup non trovato: creato solo l'eseguibile in .\publish" -ForegroundColor Yellow
    Write-Host "Installa Inno Setup 6 da https://jrsoftware.org/isdl.php per generare il setup." -ForegroundColor Yellow
    return
}

Write-Host "==> Build installer con Inno Setup" -ForegroundColor Cyan
& $iscc "$root\installer\installer.iss"
if ($LASTEXITCODE -ne 0) { throw "ISCC failed" }

Write-Host ""
Write-Host "FATTO. Installer in: $root\dist" -ForegroundColor Green
