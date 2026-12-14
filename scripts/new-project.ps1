<#
.SYNOPSIS
    Initialise un nouveau projet avec le systeme de skills AI Delivery Team.

.DESCRIPTION
    Copie le dossier common/ + la plateforme choisie (web, mobile ou desktop) dans
    <projet>\.claude\skills\, puis depose CLAUDE.md et INTAKE.md a la racine du projet.
    Depose aussi les sous-agents Claude Code dans <projet>\.claude\agents\, les controles
    automatiques dans <projet>\.claude\hooks\ et, s'il n'existe pas encore, un
    .claude\settings.json (modele des sous-agents, fork et agent de plan integres desactives,
    controles branches) copie de hooks\settings.reference.json.
    Depose enfin PROJECT_STATE.md, le tableau de bord du projet (phase 0 en cours, code
    couleur en place), au nom du dossier et a la date du jour, s'il n'existe pas encore.
    DECISION_LOG.md n'est pas copie : Claude le cree au demarrage.

.PARAMETER Platform
    web | mobile | desktop

.PARAMETER Path
    Dossier du projet cible (cree s'il n'existe pas).

.PARAMETER Force
    Ecrase CLAUDE.md / INTAKE.md s'ils existent deja dans le projet. PROJECT_STATE.md n'est
    jamais ecrase : il porte l'etat reel du projet.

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
$hooksSrc    = Join-Path $SkilsRoot 'hooks'
$settingsRef = Join-Path $hooksSrc 'settings.reference.json'
$platformSrc = Join-Path $SkilsRoot $Platform
$claudeSrc   = Join-Path $platformSrc 'templates\CLAUDE.md'
$intakeSrc   = Join-Path $platformSrc 'templates\INTAKE.md'
$stateSrc    = Join-Path $platformSrc 'templates\PROJECT_STATE.md'

# Verifications de la source
foreach ($p in @($commonSrc, $agentsSrc, $hooksSrc, $settingsRef, $platformSrc, $claudeSrc, $intakeSrc, $stateSrc)) {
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

# Copie d'un fichier texte en UTF-8 sans BOM, fins de ligne LF : bash refuse les scripts en CRLF.
function Copy-Lf {
    param([string]$Src, [string]$DestFile)
    $text = [System.IO.File]::ReadAllText($Src).Replace("`r`n", "`n")
    [System.IO.File]::WriteAllText($DestFile, $text, (New-Object System.Text.UTF8Encoding($false)))
}

# Controles automatiques Claude Code : .claude/hooks/ (voir common/13, 14 et 15). Les scripts
# fournis sont mis a jour ; la liste d'exceptions du projet n'est jamais ecrasee.
$hooksDest = Join-Path $Path '.claude\hooks'
New-Item -ItemType Directory -Force -Path $hooksDest | Out-Null
$hookFiles = @(Get-ChildItem -LiteralPath $hooksSrc -File -Filter '*.sh')
foreach ($hookFile in $hookFiles) {
    Copy-Lf -Src $hookFile.FullName -DestFile (Join-Path $hooksDest $hookFile.Name)
}
$exceptionsFile = Join-Path $hooksDest 'finition-exceptions.txt'
if (-not (Test-Path -LiteralPath $exceptionsFile)) {
    Copy-Lf -Src (Join-Path $hooksSrc 'finition-exceptions.txt') -DestFile $exceptionsFile
}
Write-Host "Controles        : .claude\hooks ($($hookFiles.Count) scripts)" -ForegroundColor Green

# Reglages Claude Code (voir common/15-delegation-and-models.md), copies de
# hooks/settings.reference.json :
#   - modele d'un sous-agent lance sans modele explicite ;
#   - fork et agent de plan integres desactives : ils reprennent toujours le modele de la session ;
#   - controles automatiques : modele des sous-agents, finition, rappel de suivi.
# Le fichier est cree seulement s'il n'existe pas : un settings.json existant n'est jamais modifie.
$settingsFile = Join-Path $Path '.claude\settings.json'
if (-not (Test-Path $settingsFile)) {
    Copy-Lf -Src $settingsRef -DestFile $settingsFile
    Write-Host "Depose           : .claude\settings.json (sous-agents et controles)" -ForegroundColor Green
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
    if (($settingsText -notmatch 'controle-modele\.sh') -or ($settingsText -notmatch 'controle-finition\.sh') -or ($settingsText -notmatch 'rappel-suivi\.sh')) {
        $missing += ('"hooks": le bloc complet est dans ' + $settingsRef)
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

# Tableau de bord : depose une seule fois, au nom du dossier et a la date du jour, en UTF-8
# sans BOM et fins de ligne LF. Jamais ecrase, meme avec -Force (voir common/14).
$stateDest = Join-Path $Path 'PROJECT_STATE.md'
if (Test-Path -LiteralPath $stateDest) {
    Write-Host "Conserve (existe deja) : PROJECT_STATE.md -- jamais ecrase, il porte l'etat du projet" -ForegroundColor Yellow
}
else {
    $stateText = [System.IO.File]::ReadAllText($stateSrc).Replace("`r`n", "`n")
    $stateText = $stateText.Replace('NOM-DU-PROJET', (Split-Path $Path -Leaf))
    $stateText = $stateText.Replace('AAAA-MM-JJ', (Get-Date -Format 'yyyy-MM-dd'))
    [System.IO.File]::WriteAllText($stateDest, $stateText, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "Depose           : PROJECT_STATE.md (tableau de bord, phase 0 en cours)" -ForegroundColor Green
}

# Recapitulatif + etapes suivantes
Write-Host ""
Write-Host "[OK] Projet '$Platform' initialise : $Path" -ForegroundColor Cyan
Write-Host ""
Write-Host "Prochaines etapes :" -ForegroundColor Cyan
Write-Host "  1. Ouvre le dossier du projet dans Claude Code."
Write-Host "  2. Remplis INTAKE.md avec ton cahier des charges (et le nom du projet dans CLAUDE.md)."
Write-Host "  3. Dis a Claude : Lis INTAKE.md et lance le projet selon le skill."
Write-Host "  4. Suis l'avancement dans PROJECT_STATE.md : tuiles d'etat et diagrammes en couleur, legende en tete."
Write-Host "     Affichage : GitHub, ou VS Code avec l'extension Markdown Preview Mermaid Support."

# Sous Windows, Claude Code lance les controles dans Git Bash, fourni avec Git for Windows.
if (($PSVersionTable.PSVersion.Major -lt 6) -or $IsWindows) {
    $bashOk = [bool]$env:CLAUDE_CODE_GIT_BASH_PATH
    $gitCmd = Get-Command git.exe -ErrorAction SilentlyContinue | Select-Object -First 1
    if ((-not $bashOk) -and $gitCmd) {
        $dir = Split-Path $gitCmd.Source -Parent
        for ($i = 0; ($i -lt 3) -and $dir -and (-not $bashOk); $i++) {
            $bashOk = Test-Path -LiteralPath (Join-Path $dir 'bin\bash.exe')
            $dir = Split-Path $dir -Parent
        }
    }
    if (-not $bashOk) {
        Write-Host ""
        Write-Host "Attention : Git Bash introuvable. Claude Code lance les controles de .claude\hooks dans" -ForegroundColor Yellow
        Write-Host "  Git Bash ; sans lui, il bloque aussi les sous-agents. Installe Git for Windows." -ForegroundColor Yellow
    }
}
