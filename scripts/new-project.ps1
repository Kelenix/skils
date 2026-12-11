<#
.SYNOPSIS
    Initialise un nouveau projet avec le systeme de skills AI Delivery Team.

.DESCRIPTION
    Copie le dossier common/ + la plateforme choisie (web, mobile ou desktop) dans
    <projet>\.claude\skills\, puis depose CLAUDE.md et INTAKE.md a la racine du projet.
    Depose aussi les sous-agents Claude Code dans <projet>\.claude\agents\ et, s'il n'existe
    pas encore, un .claude\settings.json avec les reglages des sous-agents (modele par defaut,
    fork et agent de plan integres desactives).
    PROJECT_STATE.md et DECISION_LOG.md ne sont PAS copies : Claude les cree au demarrage.

.PARAMETER Platform
    web | mobile | desktop

.PARAMETER Path
    Dossier du projet cible (cree s'il n'existe pas).

.PARAMETER Force
    Ecrase CLAUDE.md / INTAKE.md s'ils existent deja dans le projet.

.EXAMPLE
    .\scripts\new-project.ps1 -Platform web -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-app"

.EXAMPLE
    .\scripts\new-project.ps1 -Platform mobile -Path "..\ma-super-app" -Force

.EXAMPLE
    .\scripts\new-project.ps1 -Platform desktop -Path "C:\Users\LionelDJOUAKA\Documents\SVILUPPO\mon-logiciel"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('web', 'mobile', 'desktop')]
    [string]$Platform,

    [Parameter(Mandatory = $true)]
    [string]$Path,

    [switch]$Force
)

$ErrorActionPreference = 'Stop'

# Racine du depot skils = dossier parent de scripts/
$SkilsRoot = Split-Path $PSScriptRoot -Parent

$commonSrc   = Join-Path $SkilsRoot 'common'
$agentsSrc   = Join-Path $SkilsRoot 'agents'
$platformSrc = Join-Path $SkilsRoot $Platform
$claudeSrc   = Join-Path $platformSrc 'templates\CLAUDE.md'
$intakeSrc   = Join-Path $platformSrc 'templates\INTAKE.md'

# Verifications de la source
foreach ($p in @($commonSrc, $agentsSrc, $platformSrc, $claudeSrc, $intakeSrc)) {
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

# Sous-agents Claude Code : .claude/agents/. Les fiches fournies sont mises a jour, les autres
# fiches du projet ne sont pas touchees.
$agentsDest = Join-Path $Path '.claude\agents'
New-Item -ItemType Directory -Force -Path $agentsDest | Out-Null
$agentFiles = @(Get-ChildItem -LiteralPath $agentsSrc -File -Filter '*.md')
foreach ($agentFile in $agentFiles) {
    Copy-Item -LiteralPath $agentFile.FullName -Destination (Join-Path $agentsDest $agentFile.Name) -Force
}
Write-Host "Sous-agents      : .claude\agents ($($agentFiles.Count) fiches)" -ForegroundColor Green

# Reglages des sous-agents (voir common/15-delegation-and-models.md) :
#   - modele d'un sous-agent lance sans modele explicite ;
#   - fork et agent de plan integres desactives : ils reprennent toujours le modele de la session.
# Le fichier est cree seulement s'il n'existe pas : un settings.json existant n'est jamais modifie.
$settingsFile = Join-Path $Path '.claude\settings.json'
if (-not (Test-Path $settingsFile)) {
    $settingsJson = @(
        '{',
        '  "env": {',
        '    "CLAUDE_CODE_SUBAGENT_MODEL": "sonnet"',
        '  },',
        '  "permissions": {',
        '    "deny": [',
        '      "Agent(fork)",',
        '      "Agent(Plan)"',
        '    ]',
        '  }',
        '}',
        ''
    ) -join "`n"
    [System.IO.File]::WriteAllText($settingsFile, $settingsJson)
    Write-Host "Depose           : .claude\settings.json (reglages des sous-agents)" -ForegroundColor Green
}
else {
    $settingsText = [string](Get-Content -LiteralPath $settingsFile -Raw)
    $missing = @()
    if ($settingsText -notmatch 'CLAUDE_CODE_SUBAGENT_MODEL') {
        $missing += '"env": { "CLAUDE_CODE_SUBAGENT_MODEL": "sonnet" }'
    }
    if (($settingsText -notmatch 'Agent\(fork\)') -or ($settingsText -notmatch 'Agent\(Plan\)')) {
        $missing += '"permissions": { "deny": ["Agent(fork)", "Agent(Plan)"] }'
    }
    if ($missing.Count -eq 0) {
        Write-Host "Conserve (existe deja) : .claude\settings.json" -ForegroundColor Yellow
    }
    else {
        Write-Host "Conserve (existe deja) : .claude\settings.json -- reglages a y ajouter a la main :" -ForegroundColor Yellow
        foreach ($line in $missing) {
            Write-Host "    $line" -ForegroundColor Yellow
        }
    }
}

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
Write-Host "  4. Suis l'avancement dans PROJECT_STATE.md (etat, diagramme, lots en cours)."
