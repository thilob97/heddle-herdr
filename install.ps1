#Requires -Version 5.1
<#
.SYNOPSIS
  Installiert die heddle-Mods in Herdrs Mod-Ordner
  ($env:HERDR_APP_HOME oder ~/.config/herdr-app)\mods\<name>.

.DESCRIPTION
  Ohne Optionen wird das neueste Release geladen und kopiert.
  -Link verlinkt einen Checkout (Entwicklung, Hot Reload),
  -FromDir kopiert aus einem Checkout, -Uninstall entfernt die Mods.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File install.ps1

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File install.ps1 -Link -FromDir .
#>
param(
  [switch]$Link,
  [string]$FromDir,
  [string]$Tarball,
  [string]$Version,
  [switch]$Uninstall,
  [switch]$Force,
  [switch]$NoVerify
)

$ErrorActionPreference = "Stop"
$Repo = "thilob97/heddle-herdr"
$Mods = @("fabric", "fabric-sidebar", "fabric-toast", "agents-filtered")
$Asset = "heddle-herdr-mods.tar.gz"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AppHome = if ($env:HERDR_APP_HOME) { $env:HERDR_APP_HOME } else { Join-Path $HOME ".config\herdr-app" }
$Dest = Join-Path $AppHome "mods"
$Manifest = Join-Path $AppHome "heddle-herdr-install.txt"

function Say($text) { Write-Host $text }
function Die($text) { Write-Error "install.ps1: $text"; exit 1 }

function Get-Managed {
  if (-not (Test-Path -LiteralPath $Manifest)) { return @() }
  return @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -and -not $_.StartsWith("#") })
}

function Remove-Target($path) {
  if (-not (Test-Path -LiteralPath $path)) { return }
  $item = Get-Item -LiteralPath $path -Force
  if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    # Junction/Symlink: nur die Verknüpfung löschen, nie das Ziel.
    [System.IO.Directory]::Delete($path)
  } else {
    Remove-Item -LiteralPath $path -Recurse -Force
  }
}

if ($Uninstall) {
  $names = Get-Managed
  if ($names.Count -eq 0) { $names = $Mods }
  foreach ($name in $names) {
    $target = Join-Path $Dest $name
    if (Test-Path -LiteralPath $target) {
      Remove-Target $target
      Say "entfernt: $target"
    }
  }
  Remove-Item -LiteralPath $Manifest -Force -ErrorAction SilentlyContinue
  Say "Fertig."
  exit 0
}

$Temp = Join-Path ([System.IO.Path]::GetTempPath()) ("heddle-herdr-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $Temp -Force | Out-Null
try {
  $Source = $null

  if ($Tarball) {
    if (-not (Test-Path -LiteralPath $Tarball)) { Die "Archiv fehlt: $Tarball" }
    $extract = Join-Path $Temp "aus"
    New-Item -ItemType Directory -Path $extract -Force | Out-Null
    tar.exe -xzf $Tarball -C $extract
    if ($LASTEXITCODE -ne 0) { Die "Archiv lässt sich nicht entpacken: $Tarball" }
    $Source = $extract
  } elseif ($Link -or $FromDir) {
    $Source = if ($FromDir) { (Resolve-Path -LiteralPath $FromDir).Path } else { $ScriptDir }
    if (-not (Test-Path -LiteralPath (Join-Path $Source "mods"))) {
      Die "$Source\mods fehlt; -Link/-FromDir braucht einen Checkout"
    }
  } else {
    $base = if ($Version) {
      "https://github.com/$Repo/releases/download/$Version"
    } else {
      "https://github.com/$Repo/releases/latest/download"
    }
    $tarballPath = Join-Path $Temp $Asset
    $sumsPath = Join-Path $Temp "SHA256SUMS"
    Say "Lade $base/$Asset"
    Invoke-WebRequest -Uri "$base/$Asset" -OutFile $tarballPath -UseBasicParsing
    Invoke-WebRequest -Uri "$base/SHA256SUMS" -OutFile $sumsPath -UseBasicParsing

    $expected = (Get-Content -LiteralPath $sumsPath |
      Where-Object { $_ -match "\s$([regex]::Escape($Asset))$" } |
      ForEach-Object { ($_ -split '\s+')[0] } | Select-Object -First 1)
    if (-not $expected) { Die "SHA256SUMS nennt $Asset nicht" }
    $actual = (Get-FileHash -LiteralPath $tarballPath -Algorithm SHA256).Hash.ToLower()
    if ($actual -ne $expected.ToLower()) { Die "Prüfsumme falsch: $actual statt $expected" }

    $extract = Join-Path $Temp "aus"
    New-Item -ItemType Directory -Path $extract -Force | Out-Null
    tar.exe -xzf $tarballPath -C $extract
    if ($LASTEXITCODE -ne 0) { Die "Archiv lässt sich nicht entpacken" }
    $Source = $extract
  }

  if ($Link -and -not $FromDir) { $Source = $ScriptDir }
  if (-not (Test-Path -LiteralPath (Join-Path $Source "mods"))) { Die "$Source\mods fehlt" }

  New-Item -ItemType Directory -Path $Dest -Force | Out-Null
  $managed = Get-Managed

  foreach ($name in $Mods) {
    $target = Join-Path $Dest $name
    if (Test-Path -LiteralPath $target) {
      if (($managed -contains $name) -or $Force) {
        Remove-Target $target
      } else {
        Die "$target existiert und stammt nicht von diesem Installer. Vorhandenes entfernen oder -Force nutzen."
      }
    }
    if ($Link) {
      New-Item -ItemType Junction -Path $target -Target (Join-Path $Source "mods\$name") | Out-Null
      Say "verlinkt: $target"
    } else {
      Copy-Item -LiteralPath (Join-Path $Source "mods\$name") -Destination $target -Recurse
      foreach ($extra in @("gpui-kit.d.ts", "herdr.d.ts", "jsconfig.json")) {
        Remove-Item -LiteralPath (Join-Path $target $extra) -Force -ErrorAction SilentlyContinue
      }
      Say "kopiert: $target"
    }
  }

  $lines = @("# Von heddle-herdr installiert ($(if ($Link) { 'link' } else { 'copy' }))") + $Mods
  Set-Content -LiteralPath $Manifest -Value $lines -Encoding ASCII

  if (-not $NoVerify -and (Get-Command herdr-app -ErrorAction SilentlyContinue)) {
    foreach ($name in $Mods) {
      & herdr-app check (Join-Path $Dest $name)
      if ($LASTEXITCODE -ne 0) { Die "herdr-app check $name fehlgeschlagen" }
    }
  }
  Say "Fertig. Herdr lädt die Mods aus $Dest."
} finally {
  Remove-Item -LiteralPath $Temp -Recurse -Force -ErrorAction SilentlyContinue
}
