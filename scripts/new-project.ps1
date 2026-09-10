<#
.SYNOPSIS
    Initializes a new project with the AI Delivery Team skills system.

.DESCRIPTION
    Copies the common/ folder + the chosen platform (web or mobile) into
    <project>\.claude\skills\, then places CLAUDE.md and INTAKE.md at the project root.
    PROJECT_STATE.md and DECISION_LOG.md are NOT copied: Claude creates them at startup.

.PARAMETER Platform
    web | mobile

.PARAMETER Path
    Target project folder (created if it doesn't exist).

.PARAMETER Force
    Overwrites CLAUDE.md / INTAKE.md if they already exist in the project.

.EXAMPLE
    .\scripts\new-project.ps1 -Platform web -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\my-app"

.EXAMPLE
    .\scripts\new-project.ps1 -Platform mobile -Path "..\my-super-app" -Force
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('web', 'mobile')]
    [string]$Platform,

    [Parameter(Mandatory = $true)]
    [string]$Path,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# Root of the skils repo = parent folder of scripts/
$SkilsRoot = Split-Path $PSScriptRoot -Parent

$commonSrc   = Join-Path $SkilsRoot 'common'
$platformSrc = Join-Path $SkilsRoot $Platform
$claudeSrc   = Join-Path $platformSrc 'templates\CLAUDE.md'
$intakeSrc   = Join-Path $platformSrc 'templates\INTAKE.md'

# Source checks
foreach ($p in @($commonSrc, $platformSrc, $claudeSrc, $intakeSrc)) {
    if (-not (Test-Path $p)) {
        throw "Not found in skils source: $p"
    }
}

# Target project creation
if (-not (Test-Path $Path)) {
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
    Write-Host "Project folder created: $Path" -ForegroundColor Green
}
$Path = (Resolve-Path $Path).Path

# .claude/skills/
$skillsDest = Join-Path $Path '.claude\skills'
New-Item -ItemType Directory -Force -Path $skillsDest | Out-Null

# Copy common/ + platform
Copy-Item $commonSrc   -Destination $skillsDest -Recurse -Force
Copy-Item $platformSrc -Destination $skillsDest -Recurse -Force
Write-Host "Skills copied    : .claude\skills\common + .claude\skills\$Platform" -ForegroundColor Green

# Place CLAUDE.md and INTAKE.md at the root (without overwriting unless -Force)
function Copy-IfAbsent {
    param([string]$Src, [string]$DestFile)
    $name = [System.IO.Path]::GetFileName($DestFile)
    if ((Test-Path $DestFile) -and (-not $Force)) {
        Write-Host "Kept (already exists): $name -- use -Force to overwrite" -ForegroundColor Yellow
    }
    else {
        Copy-Item $Src -Destination $DestFile -Force
        Write-Host "Placed           : $name" -ForegroundColor Green
    }
}
Copy-IfAbsent -Src $claudeSrc -DestFile (Join-Path $Path 'CLAUDE.md')
Copy-IfAbsent -Src $intakeSrc -DestFile (Join-Path $Path 'INTAKE.md')

# Summary + next steps
Write-Host ""
Write-Host "[OK] Project '$Platform' initialized: $Path" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Open the project folder in Claude Code."
Write-Host "  2. Fill in INTAKE.md with your specification (and the project name in CLAUDE.md)."
Write-Host "  3. Tell Claude: Read INTAKE.md and launch the project according to the skill."
