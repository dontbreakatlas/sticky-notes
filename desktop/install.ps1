# Puts Sticky Notes on this PC, for the current user only. No administrator rights needed.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
if ([Environment]::OSVersion.Version.Major -lt 10) { Write-Host 'Sticky Notes needs Windows 10 or newer.'; exit 1 }
$arch = $env:PROCESSOR_ARCHITECTURE
if ($env:PROCESSOR_ARCHITEW6432) { $arch = $env:PROCESSOR_ARCHITEW6432 }
$sums = @{ 'win32-x64' = '@win32-x64@'; 'win32-arm64' = '@win32-arm64@' }
if ($arch -eq 'AMD64') { $kind = 'win32-x64' } elseif ($arch -eq 'ARM64') { $kind = 'win32-arm64' } else { Write-Host 'Sticky Notes needs a 64-bit PC.'; exit 1 }
$base = Join-Path $env:LOCALAPPDATA 'Programs'
$app = Join-Path $base 'Sticky Notes'
$exe = Join-Path $app 'Sticky Notes.exe'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('sticky-notes-' + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
  Write-Host 'Downloading the app engine (about 130 MB)...'
  $zip = Join-Path $tmp 'engine.zip'
  (New-Object Net.WebClient).DownloadFile("https://github.com/electron/electron/releases/download/v@V@/electron-v@V@-$kind.zip", $zip)
  if ((Get-FileHash $zip -Algorithm SHA256).Hash -ne $sums[$kind]) { throw 'The download was damaged. Run this again.' }
  Write-Host 'Installing...'
  $new = Join-Path $tmp 'app'
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [IO.Compression.ZipFile]::ExtractToDirectory($zip, $new)
  $data = @'
@DATA@
'@
  $pack = Join-Path $tmp 'files.zip'
  [IO.File]::WriteAllBytes($pack, [Convert]::FromBase64String($data))
  [IO.Compression.ZipFile]::ExtractToDirectory($pack, (Join-Path $new 'resources/app'))
  Remove-Item (Join-Path $new 'resources/default_app.asar') -ErrorAction SilentlyContinue
  Rename-Item (Join-Path $new 'electron.exe') 'Sticky Notes.exe'
  # Stop only the copy that this installer put here, then replace it
  Get-Process -Name 'Sticky Notes' -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $exe } | Stop-Process -Force
  Start-Sleep -Milliseconds 800
  New-Item -ItemType Directory -Force -Path $base | Out-Null
  if (Test-Path $app) {
    if (-not (Test-Path (Join-Path $app 'resources/app/notes.html'))) { throw "Something else is already in $app. Move it away and run this again." }
    Remove-Item $app -Recurse -Force
  }
  Move-Item $new $app
  $shell = New-Object -ComObject WScript.Shell
  foreach ($place in 'Programs', 'Desktop') {
    $link = $shell.CreateShortcut((Join-Path ([Environment]::GetFolderPath($place)) 'Sticky Notes.lnk'))
    $link.TargetPath = $exe
    $link.WorkingDirectory = $app
    $link.IconLocation = (Join-Path $app 'resources\app\icon.ico')
    $link.Save()
  }
  Start-Process $exe
  Write-Host 'Done. Sticky Notes is running: press Ctrl+Shift+9 in any app.'
} finally {
  Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
