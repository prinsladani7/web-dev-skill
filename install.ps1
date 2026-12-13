<#
.SYNOPSIS
    Install the pro-web-app-builder skill for Antigravity and/or Claude Code.
.EXAMPLE
    .\install.ps1 -Project C:\path\to\project
.EXAMPLE
    .\install.ps1 -Global -Target all
#>
[CmdletBinding()]
param(
    [string]$Project,
    [switch]$Global,
    [ValidateSet("antigravity", "claude", "all")]
    [string]$Target = "antigravity",
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
$SkillName = "pro-web-app-builder"
$SourceDir = Join-Path $PSScriptRoot ".agents\skills\$SkillName"

if (-not (Test-Path (Join-Path $SourceDir "SKILL.md"))) {
    Write-Error "Skill source not found at $SourceDir"
    exit 1
}

if ($Global -and $Project) {
    Write-Error "Specify either -Project or -Global, not both."
    exit 2
}

if (-not $Global -and -not $Project) {
    $Project = (Get-Location).Path
}

function Install-SkillTo {
    param([string]$Destination)
    if ($DryRun) {
        Write-Host "[DRY-RUN] Would install '$SkillName' -> $Destination"
        return
    }
    $Parent = Split-Path -Parent $Destination
    if (-not (Test-Path $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    if (Test-Path $Destination) {
        Remove-Item -Path $Destination -Recurse -Force
    }
    Copy-Item -Path $SourceDir -Destination $Destination -Recurse -Force
    Write-Host "[OK] Installed '$SkillName' -> $Destination"
}

$Targets = @()
if ($Global) {
    $HomeDir = [Environment]::GetFolderPath("UserProfile")
    if ($Target -in @("antigravity", "all")) {
        $Targets += Join-Path $HomeDir ".gemini\config\skills\$SkillName"
    }
    if ($Target -in @("claude", "all")) {
        $Targets += Join-Path $HomeDir ".claude\skills\$SkillName"
    }
} else {
    if ($Target -in @("antigravity", "all")) {
        $Targets += Join-Path $Project ".agents\skills\$SkillName"
    }
    if ($Target -in @("claude", "all")) {
        $Targets += Join-Path $Project ".claude\skills\$SkillName"
    }
}

foreach ($Dest in $Targets) {
    Install-SkillTo -Destination $Dest
}
