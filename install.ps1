#Requires -Version 5.1
<#
.SYNOPSIS
  Installiert die heddle-Mods und -Layouts in Herdrs App-Ordner
  ($env:HERDR_APP_HOME oder ~/.config/herdr-app)\mods\<name> bzw. \layouts\<name>.json.

.DESCRIPTION
  Ohne Optionen wird das neueste Release geladen und kopiert.
  -Link verlinkt einen Checkout (Entwicklung, Hot Reload),
  -FromDir kopiert aus einem Checkout, -Uninstall entfernt Mods und Layouts.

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
$Layouts = @("fabric")
$Asset = "heddle-herdr-mods.tar.gz"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$AppHome = if ($env:HERDR_APP_HOME) { $env:HERDR_APP_HOME } else { Join-Path $HOME ".config\herdr-app" }
$Dest = Join-Path $AppHome "mods"
$LayoutDest = Join-Path $AppHome "layouts"
$Manifest = Join-Path $AppHome "heddle-herdr-install.txt"

function Say($text) { Write-Host $text }
function Die($text) { Write-Error "install.ps1: $text"; exit 1 }

function Get-Managed {
  if (-not (Test-Path -LiteralPath $Manifest)) { return @() }
  return @(Get-Content -LiteralPath $Manifest | Where-Object { $_ -and -not $_.StartsWith("#") })
}

function Test-Target($path) {
  try { return [bool](Get-Item -LiteralPath $path -Force -ErrorAction Stop) } catch { return $false }
}

function Remove-Target($path) {
  if (-not (Test-Target $path)) { return }
  $item = Get-Item -LiteralPath $path -Force
  if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
    # Junction/Symlink: nur die Verknüpfung löschen, nie das Ziel.
    if ($item.PSIsContainer) {
      [System.IO.Directory]::Delete($path)
    } else {
      [System.IO.File]::Delete($path)
    }
  } else {
    Remove-Item -LiteralPath $path -Recurse -Force
  }
}

function New-FileLink($path, $target) {
  try {
    New-Item -ItemType SymbolicLink -Path $path -Target $target -ErrorAction Stop | Out-Null
    Say "verlinkt: $path"
  } catch {
    # Ohne Developer Mode/Admin bleibt der Hardlink; er braucht dasselbe Laufwerk.
    New-Item -ItemType HardLink -Path $path -Target $target -ErrorAction Stop | Out-Null
    Say "verlinkt (Hardlink): $path"
  }
}

if ($Uninstall) {
  $names = Get-Managed
  if ($names.Count -eq 0) {
    $names = @($Mods | ForEach-Object { "mods/$_" }) + @($Layouts | ForEach-Object { "layouts/$_.json" })
  }
  foreach ($entry in $names) {
    $target = if ($entry.Contains("/")) {
      Join-Path $AppHome $entry
    } else {
      Join-Path $Dest $entry
    }
    if (Test-Target $target) {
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
  $installed = @()

  foreach ($name in $Mods) {
    $entry = "mods/$name"
    $target = Join-Path $Dest $name
    if (Test-Target $target) {
      if (($managed -contains $entry) -or ($managed -contains $name) -or $Force) {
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
    $installed += $entry
  }

  foreach ($name in $Layouts) {
    $src = Join-Path (Join-Path $Source "layouts") "$name.json"
    if (-not (Test-Path -LiteralPath $src)) {
      Say "übersprungen: layouts/$name.json ist im Paket nicht enthalten"
      continue
    }
    New-Item -ItemType Directory -Path $LayoutDest -Force | Out-Null
    $entry = "layouts/$name.json"
    $target = Join-Path $LayoutDest "$name.json"
    if (Test-Target $target) {
      if (($managed -contains $entry) -or $Force) {
        Remove-Target $target
      } else {
        Die "$target existiert und stammt nicht von diesem Installer. Vorhandenes entfernen oder -Force nutzen."
      }
    }
    if ($Link) {
      New-FileLink $target $src
    } else {
      Copy-Item -LiteralPath $src -Destination $target
      Say "kopiert: $target"
    }
    $installed += $entry
  }

  $lines = @("# Von heddle-herdr installiert ($(if ($Link) { 'link' } else { 'copy' }))") + $installed
  Set-Content -LiteralPath $Manifest -Value $lines -Encoding ASCII

  if (-not $NoVerify -and (Get-Command herdr-app -ErrorAction SilentlyContinue)) {
    foreach ($name in $Mods) {
      & herdr-app check (Join-Path $Dest $name)
      if ($LASTEXITCODE -ne 0) { Die "herdr-app check $name fehlgeschlagen" }
    }
  }
  Say "Fertig. Herdr lädt die Mods aus $Dest und die Layouts aus $LayoutDest."
} finally {
  Remove-Item -LiteralPath $Temp -Recurse -Force -ErrorAction SilentlyContinue
}
