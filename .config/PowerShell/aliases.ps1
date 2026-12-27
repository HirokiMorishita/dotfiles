function fuzzy_ghq_cd_command {
  $selectedDir = ghq list --full-path | fzf +m
  if ($selectedDir) {
    Set-Location -LiteralPath $selectedDir
  }
}

Set-Alias -Name fgcd -Value fuzzy_ghq_cd_command
Set-Alias -Name orca-sbx -Value (Join-Path $PSScriptRoot '../../orca-sbx.ps1')