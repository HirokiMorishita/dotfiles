# DO NOT RUN ON ISE
# Set-ExecutionPolicy -Scope Process Unrestricted

# envs
$newPath = @(
  "$env:USERPROFILE\bin"
  "$env:LOCALAPPDATA\Microsoft\WindowsApps"
) -join ";"

[System.Environment]::SetEnvironmentVariable("PATH", $newPath, "User")
$env:PATH = $newPath + ";" + $env:PATH

$ErrorActionPreference = "Stop"

$DOTFILES = "$env:USERPROFILE\.dotfiles"

Set-Location $DOTFILES
git config --global core.autoCRLF false
git submodule update --init

winget install -e --id Microsoft.WindowsTerminal --version 1.25.3551.0 --exact --source winget
winget install -e --id Microsoft.PowerShell --version 7.6.6.0 --exact --source winget
winget install -e --id Microsoft.PowerToys --version 0.103.3551 --exact --source winget
winget install -e --id DevToys-app.DevToys --version 2.0-preview.9 --exact --source winget
winget install -e --id Obsidian.Obsidian --version 1.16.2 --exact --source winget
winget install -e --id Docker.sbx --version 0.57.0 --exact --source winget
winget install -e --id GitHub.cli --version 2.108.0 --exact --source winget

# profile
$PSUSERHOME = $profile -replace "^(.*)\\.*$", "`$1" -replace "^(.*)\\.*$", "`$1"
## Windows Powershell
New-Item $PSUSERHOME\WindowsPowerShell -Force -ItemType Directory

# vscode
New-Item $env:APPDATA\Code\User -Force -ItemType Directory
New-Item $env:APPDATA\Code\User\snippets -Force -ItemType Directory

# Windows Terminal
New-Item -Path $env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState -Force -ItemType Directory

# ssh
New-Item -Path $env:USERPROFILE\.ssh -Force -ItemType Directory

# runas
Start-Process powershell.exe ("-NoProfile -noexit -ExecutionPolicy Unrestricted -Command cd " + $env:USERPROFILE + "\.dotfiles; .\runas.ps1") -Verb runas

# ghq
New-Item $env:USERPROFILE\src -Force -ItemType Directory

