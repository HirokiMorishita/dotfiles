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
winget install -e --id x-motemen.ghq --version 1.10.1 --source winget
winget install -e --id junegunn.fzf --version 0.72.0 --source winget

# ghq の設定
New-Item "$HOME\src" -Force -ItemType Directory | Out-Null

# PowerShell のプロファイル設定
# ドキュメントフォルダーの保存先が変更されていても対応できるよう、
# $PROFILE から 2 階層上のディレクトリを取得する。
$documents = Split-Path (Split-Path $PROFILE)

# PowerShell 起動時に $HOME を展開するため、読み込みコマンドを単一引用符で囲む。
# 先頭のドットで、関数とエイリアスを現在のセッションに読み込む。
$loader = '. "$HOME\.dotfiles\.config\PowerShell\aliases.ps1"'

# PowerShell 7 の全ホスト共通のユーザープロファイルに登録する。
$profileDirectory = Join-Path $documents "PowerShell"
New-Item $profileDirectory -Force -ItemType Directory | Out-Null
$profilePath = Join-Path $profileDirectory "profile.ps1"

# 同じ読み込みコマンドがなければ、既存の設定を残して末尾に追記する。
# ファイルの末尾に改行がない場合に備えて、コマンドの前に改行を入れる。
if (!(Test-Path -LiteralPath $profilePath) -or (Get-Content -LiteralPath $profilePath) -notcontains $loader) {
  Add-Content -LiteralPath $profilePath -Value "`r`n$loader"
}

# vscode
New-Item $env:APPDATA\Code\User -Force -ItemType Directory
New-Item $env:APPDATA\Code\User\snippets -Force -ItemType Directory

# Windows Terminal
New-Item -Path $env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState -Force -ItemType Directory

# ssh
New-Item -Path $env:USERPROFILE\.ssh -Force -ItemType Directory

# runas
Start-Process powershell.exe ("-NoProfile -noexit -ExecutionPolicy Unrestricted -Command cd " + $env:USERPROFILE + "\.dotfiles; .\runas.ps1") -Verb runas
