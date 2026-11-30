# Prüft install.ps1 in einem temporären HERDR_APP_HOME: -Link, Kopie, -Force
# und -Uninstall. Kein Netz, kein Herdr; der echte App-Ordner bleibt unberührt.
$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$work = Join-Path ([System.IO.Path]::GetTempPath()) ("heddle-herdr-test-" + [guid]::NewGuid().ToString("N"))
$app = Join-Path $work "app"
$env:HERDR_APP_HOME = $app
$installer = Join-Path $root "install.ps1"
$manifestPath = Join-Path $app "heddle-herdr-install.txt"
$layout = Join-Path $app "layouts\fabric.json"

function Fail($message) { throw "FAIL: $message" }

function Invoke-Installer([string[]]$InstallerArgs) {
  & pwsh -NoProfile -ExecutionPolicy Bypass -File $installer @InstallerArgs 2>&1 | Out-Host
  return $LASTEXITCODE
}

try {
  if ((Invoke-Installer @("-Link", "-NoVerify")) -ne 0) { Fail "install.ps1 -Link" }
  if (-not (Test-Path -LiteralPath (Join-Path $app "mods\fabric"))) { Fail "Mod fehlt nach -Link" }
  if (-not (Test-Path -LiteralPath $layout)) { Fail "Layout fehlt nach -Link" }
  $manifest = @(Get-Content -LiteralPath $manifestPath)
  if ($manifest -notcontains "mods/fabric") { Fail "Manifest nennt mods/fabric nicht" }
  if ($manifest -notcontains "layouts/fabric.json") { Fail "Manifest nennt layouts/fabric.json nicht" }

  # Erneutes -Link ersetzt die eigenen Verknüpfungen ohne -Force.
  if ((Invoke-Installer @("-Link", "-NoVerify")) -ne 0) { Fail "erneutes -Link" }

  # Kopiermodus ersetzt die Verknüpfungen durch Dateien.
  if ((Invoke-Installer @("-FromDir", $root, "-NoVerify")) -ne 0) { Fail "Kopie" }
  if ((Get-Item -LiteralPath $layout -Force).LinkType) { Fail "Layout blieb verlinkt" }
  $copied = (Get-FileHash -LiteralPath $layout -Algorithm SHA256).Hash
  $source = (Get-FileHash -LiteralPath (Join-Path $root "layouts\fabric.json") -Algorithm SHA256).Hash
  if ($copied -ne $source) { Fail "kopiertes Layout weicht ab" }

  # Fremde Datei braucht -Force.
  if ((Invoke-Installer @("-Uninstall")) -ne 0) { Fail "-Uninstall vor dem Force-Test" }
  Remove-Item -LiteralPath $app -Recurse -Force -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Path (Join-Path $app "layouts") -Force | Out-Null
  Set-Content -LiteralPath $layout -Value "{}"
  if ((Invoke-Installer @("-FromDir", $root, "-NoVerify")) -eq 0) {
    Fail "fremdes Layout wurde ohne -Force ersetzt"
  }
  if ((Invoke-Installer @("-FromDir", $root, "-NoVerify", "-Force")) -ne 0) { Fail "-Force" }
  if (-not (Test-Path -LiteralPath $layout)) { Fail "-Force hat das Layout nicht ersetzt" }

  # -Uninstall räumt Mods, Layout und Manifest ab.
  if ((Invoke-Installer @("-Uninstall")) -ne 0) { Fail "-Uninstall" }
  if (Test-Path -LiteralPath (Join-Path $app "mods\fabric")) { Fail "Mod blieb nach -Uninstall" }
  if (Test-Path -LiteralPath $layout) { Fail "Layout blieb nach -Uninstall" }
  if (Test-Path -LiteralPath $manifestPath) { Fail "Manifest blieb nach -Uninstall" }

  Write-Host "ok"
} finally {
  Remove-Item -LiteralPath $work -Recurse -Force -ErrorAction SilentlyContinue
}
