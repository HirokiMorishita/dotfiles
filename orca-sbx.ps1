#Requires -Version 7.4
[CmdletBinding()]
param(
  [Parameter(Mandatory, Position = 0)]
  [ValidateSet('setup', 'create', 'load-mcp', 'run', 'remove')]
  [string]$Action,

  [ValidateNotNullOrWhiteSpace()]
  [string]$Name,

  [ValidateNotNullOrEmpty()]
  [string]$Workspace = '.'
)

$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true

$inferNameFromWorkspace = $Action -ne 'setup' -and !$PSBoundParameters.ContainsKey('Name')
if ($Action -eq 'create' -or $inferNameFromWorkspace) {
  $workspaceDirectory = Get-Item -LiteralPath $Workspace
  if (!$workspaceDirectory.PSIsContainer -or $workspaceDirectory.PSProvider.Name -ne 'FileSystem') {
    throw "Workspace must be a directory: $Workspace"
  }
}

if ($inferNameFromWorkspace) {
  $Name = $workspaceDirectory.Name
}

$sbx = (Get-Command sbx -CommandType Application -TotalCount 1).Source

function Get-GitHubToken {
  param([string]$Gh)

  $token = & $Gh auth token --hostname github.com
  if ([string]::IsNullOrWhiteSpace($token)) {
    throw 'gh auth token did not return a GitHub token.'
  }
  return $token
}

switch ($Action) {
  'setup' {
    $gh = (Get-Command gh -CommandType Application -TotalCount 1).Source
    & $sbx login
    & $sbx secret set openai --oauth

    try {
      $githubToken = Get-GitHubToken $gh 2>$null
    } catch [System.Management.Automation.NativeCommandExitException] {
      & $gh auth login --hostname github.com
      $githubToken = Get-GitHubToken $gh
    }
    $githubToken | & $sbx secret set mcp:github:token

    $mcpOptions = @(
      '--url', 'https://api.githubcopilot.com/mcp/'
      '--header', 'Authorization: Bearer ${token}'
      '--header', 'X-MCP-Readonly: true'
      '--header', 'X-MCP-Toolsets: repos,pull_requests,issues'
    )
    & $sbx mcp add github @mcpOptions
    & $sbx setup ssh
  }
  'create' {
    $createOptions = @(
      '--name', $Name
      '--skills', 'off'
      '--static-mcp', 'none'
      '--kit', 'sbx/codex-mixin'
      '--kit', 'sbx/git-ssh-sign'
    )
    & $sbx create @createOptions shell $workspaceDirectory.FullName
    & $sbx mcp load github --sandbox $Name
  }
  'load-mcp' {
    $gh = (Get-Command gh -CommandType Application -TotalCount 1).Source
    $githubToken = Get-GitHubToken $gh
    & $sbx inspect $Name | Out-Null
    $githubToken | & $sbx secret set mcp:github:token --force
    & $sbx logout
    & $sbx login
    & $sbx daemon restart
    & $sbx run --name $Name --detach
    & $sbx mcp load github --sandbox $Name
  }
  'run' {
    & $sbx run --name $Name
  }
  'remove' {
    & $sbx rm -- $Name
  }
}
