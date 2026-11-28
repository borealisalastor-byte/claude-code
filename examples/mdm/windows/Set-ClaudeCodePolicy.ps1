<#
Deploys Claude Code managed settings as a JSON file.

Intune: Devices > Scripts and remediations > Platform scripts > Add (Windows 10 and later).
  Run this script using the logged on credentials: No
  Run script in 64 bit PowerShell Host: Yes

Claude Code reads C:\Program Files\ClaudeCode\managed-settings.json at startup
and treats it as a managed policy source. Edit the JSON below to change the
deployed settings; see https://code.claude.com/docs/en/settings for available keys.
#>

$ErrorActionPreference = 'Stop'

# Claude Code reads this file from the 64-bit Program Files only. Intune runs a
# platform script in the 32-bit PowerShell host unless "Run script in 64 bit
# PowerShell Host" is Yes, where $env:ProgramFiles names "Program Files (x86)":
# the policy lands where Claude Code never looks and the script still reports
# success. ProgramW6432 always names the 64-bit directory, and is unset only on
# a 32-bit-only Windows, where this stops instead of writing a file nothing reads.
$programFiles = if ($env:ProgramW6432) { $env:ProgramW6432 } else { $env:ProgramFiles }
if (-not $programFiles -or $programFiles -match '\(x86\)$') {
  throw "Expected the 64-bit Program Files directory, found '$programFiles'. Run this script on 64-bit Windows with 'Run script in 64 bit PowerShell Host' set to Yes."
}

$dir = Join-Path $programFiles 'ClaudeCode'
New-Item -ItemType Directory -Path $dir -Force | Out-Null

$json = @'
{
  "permissions": {
    "disableBypassPermissionsMode": "disable"
  }
}
'@

$path = Join-Path $dir 'managed-settings.json'
[System.IO.File]::WriteAllText($path, $json, (New-Object System.Text.UTF8Encoding($false)))
Write-Output "Wrote $path"
