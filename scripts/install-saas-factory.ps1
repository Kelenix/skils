<#
.SYNOPSIS
    Installe SaaS Factory et ses modèles de suivi dans un dépôt projet.
.DESCRIPTION
    Copie le skill vers .agents/skills/saas-factory, les rôles existants vers
    ses références locales, et les modèles vers docs/factory. Les documents
    de suivi existants ne sont jamais écrasés. -ForceTemplates ne force que
    le remplacement des modèles situés dans docs/factory.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Path,

    [switch]$ForceTemplates
)

$ErrorActionPreference = 'Stop'
$sourceRoot = Split-Path $PSScriptRoot -Parent
$factorySource = Join-Path $sourceRoot 'saas-factory'
$webSource = Join-Path $sourceRoot 'web'
$commonSource = Join-Path $sourceRoot 'common'

foreach ($source in @($factorySource, $webSource, $commonSource)) {
    if (-not (Test-Path -LiteralPath $source -PathType Container)) {
        throw "Source requise introuvable : $source"
    }
}

if (-not (Test-Path -LiteralPath $Path)) {
    New-Item -ItemType Directory -Path $Path -Force | Out-Null
}
$projectRoot = (Resolve-Path -LiteralPath $Path).Path
$factoryFull = (Resolve-Path -LiteralPath $factorySource).Path
if ($projectRoot.Equals($factoryFull, [System.StringComparison]::OrdinalIgnoreCase) -or
    $factoryFull.StartsWith($projectRoot.TrimEnd('\') + '\', [System.StringComparison]::OrdinalIgnoreCase)) {
    throw 'Le chemin cible ne peut pas être la source SaaS Factory ni un parent de celle-ci.'
}

$skillDestination = Join-Path $projectRoot '.agents\skills\saas-factory'
$docsDestination = Join-Path $projectRoot 'docs\factory'
New-Item -ItemType Directory -Path $skillDestination -Force | Out-Null
New-Item -ItemType Directory -Path $docsDestination -Force | Out-Null

# Mettre à jour les instructions du skill sans effacer d'autres fichiers du projet.
Copy-Item -Path (Join-Path $factorySource '*') -Destination $skillDestination -Recurse -Force

# Les rôles existants sont disponibles localement sans dupliquer leur contenu source.
# La destination est le dossier parent : relancer le script met à jour roles\web et
# roles\common au lieu de créer roles\web\web et roles\common\common.
$rolesDestination = Join-Path $skillDestination 'roles'
New-Item -ItemType Directory -Path $rolesDestination -Force | Out-Null
Copy-Item -LiteralPath $webSource -Destination $rolesDestination -Recurse -Force
Copy-Item -LiteralPath $commonSource -Destination $rolesDestination -Recurse -Force

$templateSource = Join-Path $factorySource 'templates'
Get-ChildItem -LiteralPath $templateSource -File -Filter '*.md' | ForEach-Object {
    $destination = Join-Path $docsDestination $_.Name
    if ((Test-Path -LiteralPath $destination) -and -not $ForceTemplates) {
        Write-Host "Conservé (suivi existant) : docs/factory/$($_.Name)" -ForegroundColor Yellow
        return
    }
    Copy-Item -LiteralPath $_.FullName -Destination $destination -Force
    Write-Host "Modèle installé : docs/factory/$($_.Name)" -ForegroundColor Green
}

Write-Host ''
Write-Host "SaaS Factory installé dans : $projectRoot" -ForegroundColor Cyan
Write-Host 'Skill : .agents/skills/saas-factory/'
Write-Host 'Suivi : docs/factory/'
Write-Host 'Instruction : $saas-factory Démarre le projet depuis <chemin-vers-le-cahier-des-charges>.'
