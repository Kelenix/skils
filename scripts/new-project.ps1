<#
.SYNOPSIS
    Initialise un nouveau projet avec le systeme de skills AI Delivery Team.

.DESCRIPTION
    Copie le dossier common/ + la plateforme choisie (web ou mobile) dans
    <projet>\.claude\skills\, puis depose CLAUDE.md et INTAKE.md a la racine du projet.
    PROJECT_STATE.md et DECISION_LOG.md ne sont PAS copies : Claude les cree au demarrage.

.PARAMETER Platform
    web | mobile

.PARAMETER Path
    Dossier du projet cible (cree s'il n'existe pas).

.PARAMETER Force
    Ecrase CLAUDE.md / INTAKE.md s'ils existent deja dans le projet.

.EXAMPLE
    .\scripts\new-project.ps1 -Platform web -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-app"

.EXAMPLE
    .\scripts\new-project.ps1 -Platform mobile -Path "..\ma-super-app" -Force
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

# Racine du depot skils = dossier parent de scripts/
$SkilsRoot = Split-Path $PSScriptRoot -Parent

$commonSrc   = Join-Path $SkilsRoot 'common'
$platformSrc = Join-Path $SkilsRoot $Platform
$claudeSrc   = Join-Path $platformSrc 'templates\CLAUDE.md'
$intakeSrc   = Join-Path $platformSrc 'templates\INTAKE.md'

# Verifications de la source
foreach ($p in @($commonSrc, $platformSrc, $claudeSrc, $intakeSrc)) {
    if (-not (Test-Path $p)) {
        throw "Introuvable dans la source skils : $p"
    }
}

# Creation du projet cible
if (-not (Test-Path $Path)) {
    New-Item -ItemType Directory -Force -Path $Path | Out-Null
    Write-Host "Dossier projet cree : $Path" -ForegroundColor Green
}
$Path = (Resolve-Path $Path).Path

# .claude/skills/
$skillsDest = Join-Path $Path '.claude\skills'
New-Item -ItemType Directory -Force -Path $skillsDest | Out-Null

# Copie de common/ + plateforme
Copy-Item $commonSrc   -Destination $skillsDest -Recurse -Force
Copy-Item $platformSrc -Destination $skillsDest -Recurse -Force
Write-Host "Skills copies    : .claude\skills\common + .claude\skills\$Platform" -ForegroundColor Green

# Depot de CLAUDE.md et INTAKE.md a la racine (sans ecraser sauf -Force)
function Copy-IfAbsent {
    param([string]$Src, [string]$DestFile)
    $name = [System.IO.Path]::GetFileName($DestFile)
    if ((Test-Path $DestFile) -and (-not $Force)) {
        Write-Host "Conserve (existe deja) : $name -- utilise -Force pour ecraser" -ForegroundColor Yellow
    }
    else {
        Copy-Item $Src -Destination $DestFile -Force
        Write-Host "Depose           : $name" -ForegroundColor Green
    }
}
Copy-IfAbsent -Src $claudeSrc -DestFile (Join-Path $Path 'CLAUDE.md')
Copy-IfAbsent -Src $intakeSrc -DestFile (Join-Path $Path 'INTAKE.md')

# Recapitulatif + etapes suivantes
Write-Host ""
Write-Host "[OK] Projet '$Platform' initialise : $Path" -ForegroundColor Cyan
Write-Host ""
Write-Host "Prochaines etapes :" -ForegroundColor Cyan
Write-Host "  1. Ouvre le dossier du projet dans Claude Code."
Write-Host "  2. Remplis INTAKE.md avec ton cahier des charges (et le nom du projet dans CLAUDE.md)."
Write-Host "  3. Dis a Claude : Lis INTAKE.md et lance le projet selon le skill."
