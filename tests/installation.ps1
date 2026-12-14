<#
.SYNOPSIS
    Teste les scripts d'installation du kit : new-project.ps1 et install-saas-factory.ps1.

.DESCRIPTION
    Installe des projets d'essai dans un dossier temporaire, verifie ce qui est depose, ce qui
    est conserve a la relance et ce qui est refuse, puis efface le dossier. Ecrit en ASCII :
    Windows PowerShell 5.1 lit mal un script sans BOM qui contient des accents.
    Sortie 1 si un controle echoue.

.EXAMPLE
    powershell -NoProfile -File .\tests\installation.ps1
#>
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$np = Join-Path $repo 'scripts\new-project.ps1'
$sfi = Join-Path $repo 'scripts\install-saas-factory.ps1'
$root = Join-Path ([System.IO.Path]::GetTempPath()) ('skils-tests-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $root | Out-Null
$savedPath = $env:PATH
$savedGitBash = $env:CLAUDE_CODE_GIT_BASH_PATH
$script:pass = 0
$script:fail = 0

function Assert-Check([string]$Name, [bool]$Ok) {
    if ($Ok) {
        $script:pass++
        Write-Host ('PASS  ' + $Name)
    }
    else {
        $script:fail++
        Write-Host ('FAIL  ' + $Name) -ForegroundColor Red
    }
}

function Read-Text([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return '' }
    return [System.IO.File]::ReadAllText($Path)
}

function Read-Lf([string]$Path) {
    return (Read-Text $Path).Replace("`r`n", "`n")
}

function Test-Lf([string]$Path) {
    return (Test-Path -LiteralPath $Path) -and -not ([System.IO.File]::ReadAllBytes($Path) -contains 13)
}

function Test-Bom([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    $b = [System.IO.File]::ReadAllBytes($Path)
    return ($b.Length -ge 3) -and ($b[0] -eq 0xEF) -and ($b[1] -eq 0xBB) -and ($b[2] -eq 0xBF)
}

function Get-Hash([string]$Path) {
    if (-not (Test-Path -LiteralPath $Path)) { return '' }
    return (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash
}

function Get-Count([string]$Dir, [string]$Filter) {
    if (-not (Test-Path -LiteralPath $Dir)) { return 0 }
    return @(Get-ChildItem -LiteralPath $Dir -File -Filter $Filter).Count
}

# Tableau de bord attendu : le modele de la plateforme, au nom du dossier et a la date du jour.
function Get-ExpectedState([string]$Platform, [string]$Name) {
    $text = Read-Lf (Join-Path $repo "$Platform\templates\PROJECT_STATE.md")
    return $text.Replace('NOM-DU-PROJET', $Name).Replace('AAAA-MM-JJ', (Get-Date -Format 'yyyy-MM-dd'))
}

# Lance un script d'installation et rend tout ce qu'il affiche.
function Invoke-Install([string]$Script, [hashtable]$Params) {
    return (& $Script @Params *>&1 | Out-String)
}

$nbAgents = Get-Count (Join-Path $repo 'agents') '*.md'
$nbHooks = Get-Count (Join-Path $repo 'hooks') '*.sh'

try {
    Write-Host '=== syntaxe'
    foreach ($f in @('scripts\new-project.ps1', 'scripts\install-saas-factory.ps1')) {
        $errs = $null
        $tokens = $null
        [void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $repo $f), [ref]$tokens, [ref]$errs)
        Assert-Check "syntaxe : $f" ($errs.Count -eq 0)
    }

    Write-Host '=== installation neuve (web)'
    $t1 = Join-Path $root 'web'
    $out = Invoke-Install $np @{ Platform = 'web'; Path = $t1 }
    $skills = Join-Path $t1 '.claude\skills'
    Assert-Check 'regles communes copiees' ((Get-Count (Join-Path $skills 'common') '*.md') -eq (Get-Count (Join-Path $repo 'common') '*.md'))
    Assert-Check 'skill web copie' (Test-Path (Join-Path $skills 'web\SKILL.md'))
    Assert-Check 'seulement common et web dans .claude\skills' (@(Get-ChildItem -LiteralPath $skills -Directory).Count -eq 2)
    Assert-Check "fiches d'agents : $nbAgents" ((Get-Count (Join-Path $t1 '.claude\agents') '*.md') -eq $nbAgents)
    $hooksDir = Join-Path $t1 '.claude\hooks'
    $hooks = @(Get-ChildItem -LiteralPath $hooksDir -File -Filter '*.sh')
    Assert-Check "controles : $nbHooks scripts" ($hooks.Count -eq $nbHooks)
    Assert-Check 'controles : LF et sans BOM' (@($hooks | Where-Object { -not (Test-Lf $_.FullName) -or (Test-Bom $_.FullName) }).Count -eq 0)
    Assert-Check "controles : liste d'exceptions deposee" (Test-Path (Join-Path $hooksDir 'finition-exceptions.txt'))
    $sf = Join-Path $t1 '.claude\settings.json'
    Assert-Check 'settings.json : LF et sans BOM' ((Test-Lf $sf) -and -not (Test-Bom $sf))
    Assert-Check 'settings.json : copie exacte de la reference' ((Read-Text $sf) -ceq (Read-Lf (Join-Path $repo 'hooks\settings.reference.json')))
    $json = Get-Content -LiteralPath $sf -Raw | ConvertFrom-Json
    Assert-Check 'settings.json : sous-agents sur sonnet par defaut' ($json.env.CLAUDE_CODE_SUBAGENT_MODEL -eq 'sonnet')
    $deny = @($json.permissions.deny)
    Assert-Check 'settings.json : fork et Plan refuses' (($deny -contains 'Agent(fork)') -and ($deny -contains 'Agent(Plan)') -and ($deny.Count -eq 2))
    Assert-Check 'settings.json : matcher Agent|Task' ($json.hooks.PreToolUse[0].matcher -eq 'Agent|Task')
    Assert-Check 'settings.json : matcher Write|Edit|MultiEdit' ($json.hooks.PostToolUse[0].matcher -eq 'Write|Edit|MultiEdit')
    $cmds = @($json.hooks.PreToolUse[0].hooks[0], $json.hooks.PostToolUse[0].hooks[0], $json.hooks.UserPromptSubmit[0].hooks[0], $json.hooks.Stop[0].hooks[0])
    Assert-Check 'settings.json : 4 controles lances par bash' (@($cmds | Where-Object { ($_.type -eq 'command') -and ($_.shell -eq 'bash') }).Count -eq 4)
    $names = @($cmds | ForEach-Object { if ($_.command -match 'hooks/([\w-]+\.sh)') { $Matches[1] } })
    Assert-Check 'settings.json : les 4 commandes visent des scripts deposes' (($names.Count -eq 4) -and (@($names | Where-Object { -not (Test-Path (Join-Path $hooksDir $_)) }).Count -eq 0))
    Assert-Check 'settings.json : debut et fin du rappel de suivi' (($cmds[2].command -match 'rappel-suivi\.sh" debut$') -and ($cmds[3].command -match 'rappel-suivi\.sh" fin$'))
    Assert-Check 'CLAUDE.md : copie du modele' ((Get-Hash (Join-Path $t1 'CLAUDE.md')) -eq (Get-Hash (Join-Path $repo 'web\templates\CLAUDE.md')))
    Assert-Check 'INTAKE.md : copie du modele' ((Get-Hash (Join-Path $t1 'INTAKE.md')) -eq (Get-Hash (Join-Path $repo 'web\templates\INTAKE.md')))
    $state = Join-Path $t1 'PROJECT_STATE.md'
    Assert-Check 'PROJECT_STATE.md : LF et sans BOM' ((Test-Lf $state) -and -not (Test-Bom $state))
    Assert-Check 'PROJECT_STATE.md : modele web au nom du dossier et a la date du jour' ((Read-Text $state) -ceq (Get-ExpectedState 'web' 'web'))
    Assert-Check 'PROJECT_STATE.md : plus de NOM-DU-PROJET ni de AAAA-MM-JJ' ((Test-Path $state) -and ((Read-Text $state) -notmatch 'NOM-DU-PROJET|AAAA-MM-JJ'))
    Assert-Check 'sortie : projet initialise' ($out -match "\[OK\] Projet 'web' initialise")

    Write-Host '=== relance sans -Force'
    Add-Content -LiteralPath (Join-Path $t1 'CLAUDE.md') 'MARQUEUR-UTILISATEUR'
    Add-Content -LiteralPath $state 'MARQUEUR-ETAT'
    Set-Content -LiteralPath (Join-Path $t1 '.claude\agents\perso.md') "---`nname: perso`ndescription: test`nmodel: haiku`n---`ncorps"
    Set-Content -LiteralPath (Join-Path $t1 '.claude\agents\expert.md') 'ABIME'
    Add-Content -LiteralPath (Join-Path $hooksDir 'finition-exceptions.txt') 'content/*'
    Set-Content -LiteralPath (Join-Path $hooksDir 'controle-modele.sh') 'ABIME'
    $settingsHash = Get-Hash $sf
    $out = Invoke-Install $np @{ Platform = 'web'; Path = $t1 }
    Assert-Check "liste d'exceptions du projet gardee" ((Read-Text (Join-Path $hooksDir 'finition-exceptions.txt')) -match 'content/\*')
    Assert-Check 'script de controle remis a jour' ((Read-Text (Join-Path $hooksDir 'controle-modele.sh')) -ceq (Read-Lf (Join-Path $repo 'hooks\controle-modele.sh')))
    Assert-Check 'CLAUDE.md garde' ((Read-Text (Join-Path $t1 'CLAUDE.md')) -match 'MARQUEUR-UTILISATEUR')
    Assert-Check 'PROJECT_STATE.md garde' ((Read-Text $state) -match 'MARQUEUR-ETAT')
    Assert-Check 'fiche ajoutee par le projet gardee' (Test-Path (Join-Path $t1 '.claude\agents\perso.md'))
    Assert-Check 'fiche fournie remise a jour' ((Get-Hash (Join-Path $t1 '.claude\agents\expert.md')) -eq (Get-Hash (Join-Path $repo 'agents\expert.md')))
    Assert-Check 'settings.json inchange' ((Get-Hash $sf) -eq $settingsHash)
    Assert-Check 'sortie : settings.json conserve, rien a y ajouter' (($out -match 'Conserve \(existe deja\) : \.claude\\settings\.json') -and ($out -notmatch 'reglages a y ajouter'))
    Assert-Check 'sortie : PROJECT_STATE.md jamais ecrase' ($out -match 'PROJECT_STATE\.md -- jamais ecrase')

    Write-Host '=== relance avec -Force'
    $out = Invoke-Install $np @{ Platform = 'web'; Path = $t1; Force = $true }
    Assert-Check 'CLAUDE.md remplace par le modele' ((Get-Hash (Join-Path $t1 'CLAUDE.md')) -eq (Get-Hash (Join-Path $repo 'web\templates\CLAUDE.md')))
    Assert-Check 'PROJECT_STATE.md garde, meme avec -Force' ((Read-Text $state) -match 'MARQUEUR-ETAT')

    Write-Host '=== settings.json existant sans les reglages du kit (mobile)'
    $t2 = Join-Path $root 'mobile'
    New-Item -ItemType Directory -Force -Path (Join-Path $t2 '.claude') | Out-Null
    $sf2 = Join-Path $t2 '.claude\settings.json'
    [System.IO.File]::WriteAllText($sf2, '{"permissions":{"allow":["Bash(npm test)"]}}')
    $h2 = Get-Hash $sf2
    $out = Invoke-Install $np @{ Platform = 'mobile'; Path = $t2 }
    Assert-Check 'settings.json existant non modifie' ((Get-Hash $sf2) -eq $h2)
    Assert-Check 'sortie : variable des sous-agents a ajouter' ($out -match 'CLAUDE_CODE_SUBAGENT_MODEL')
    Assert-Check 'sortie : refus du fork et de Plan a ajouter' ($out -match 'Agent\(fork\)')
    Assert-Check 'sortie : bloc hooks a reprendre' ($out -match '"hooks": le bloc complet est dans .*settings\.reference\.json')
    Assert-Check 'controles deposes quand meme' ((Get-Count (Join-Path $t2 '.claude\hooks') '*.sh') -eq $nbHooks)
    Assert-Check 'skill mobile copie' (Test-Path (Join-Path $t2 '.claude\skills\mobile\SKILL.md'))
    Assert-Check 'PROJECT_STATE.md : modele mobile' ((Read-Text (Join-Path $t2 'PROJECT_STATE.md')) -ceq (Get-ExpectedState 'mobile' 'mobile'))
    [System.IO.File]::WriteAllText($sf2, '{"env":{"CLAUDE_CODE_SUBAGENT_MODEL":"haiku"}}')
    $out = Invoke-Install $np @{ Platform = 'mobile'; Path = $t2 }
    Assert-Check 'settings.json partiel : seuls les reglages absents sont indiques' (($out -match 'Agent\(fork\)') -and ($out -match '"hooks":') -and ($out -notmatch '"env": \{'))
    Assert-Check 'settings.json partiel non modifie' ((Read-Text $sf2) -eq '{"env":{"CLAUDE_CODE_SUBAGENT_MODEL":"haiku"}}')
    [System.IO.File]::WriteAllText($sf2, '')
    $out = Invoke-Install $np @{ Platform = 'mobile'; Path = $t2 }
    Assert-Check 'settings.json vide : pas d''erreur, reglages indiques' (($out -match 'CLAUDE_CODE_SUBAGENT_MODEL') -and ($out -match 'Agent\(fork\)'))

    Write-Host '=== desktop, chemin avec espaces et accents'
    $name3 = 'mon projet ' + [char]0x00E9 + 't' + [char]0x00E9
    $t3 = Join-Path $root ('dossier 3\' + $name3)
    $out = Invoke-Install $np @{ Platform = 'desktop'; Path = $t3 }
    Assert-Check "fiches d'agents" ((Get-Count (Join-Path $t3 '.claude\agents') '*.md') -eq $nbAgents)
    Assert-Check 'controles' ((Get-Count (Join-Path $t3 '.claude\hooks') '*.sh') -eq $nbHooks)
    Assert-Check 'settings.json' (Test-Path (Join-Path $t3 '.claude\settings.json'))
    Assert-Check 'PROJECT_STATE.md : modele desktop, nom accentue intact' ((Read-Text (Join-Path $t3 'PROJECT_STATE.md')) -ceq (Get-ExpectedState 'desktop' $name3))
    Assert-Check 'sortie : pas d''avertissement Git Bash' ($out -notmatch 'Git Bash introuvable')

    Write-Host '=== chemin relatif'
    Push-Location $root
    try {
        $out = Invoke-Install $np @{ Platform = 'web'; Path = 'relatif\proj' }
    }
    finally {
        Pop-Location
    }
    Assert-Check 'projet cree sous le dossier courant' (Test-Path (Join-Path $root 'relatif\proj\.claude\settings.json'))
    Assert-Check 'PROJECT_STATE.md au nom du dossier' ((Read-Text (Join-Path $root 'relatif\proj\PROJECT_STATE.md')) -ceq (Get-ExpectedState 'web' 'proj'))

    Write-Host '=== SaaS Factory'
    $t4 = Join-Path $root 'saas'
    $out = Invoke-Install $sfi @{ Path = $t4 }
    $skill = Join-Path $t4 '.agents\skills\saas-factory'
    Assert-Check 'skill installe' (Test-Path (Join-Path $skill 'SKILL.md'))
    Assert-Check 'regles 14 et 15 dans les roles communs' ((Test-Path (Join-Path $skill 'roles\common\14-live-tracking.md')) -and (Test-Path (Join-Path $skill 'roles\common\15-delegation-and-models.md')))
    Assert-Check 'roles web' (Test-Path (Join-Path $skill 'roles\web\SKILL.md'))
    $nbTemplates = Get-Count (Join-Path $repo 'saas-factory\templates') '*.md'
    Assert-Check "$nbTemplates modeles de suivi dans docs\factory" ((Get-Count (Join-Path $t4 'docs\factory') '*.md') -eq $nbTemplates)
    $stateSaas = Join-Path $t4 'docs\factory\STATE.md'
    Assert-Check 'STATE.md avec son diagramme' ((Read-Text $stateSaas) -match 'flowchart LR')
    Add-Content -LiteralPath $stateSaas 'MARQUEUR-SUIVI'
    $out = Invoke-Install $sfi @{ Path = $t4 }
    Assert-Check 'relance : pas de roles\web\web ni de roles\common\common' ((-not (Test-Path (Join-Path $skill 'roles\web\web'))) -and (-not (Test-Path (Join-Path $skill 'roles\common\common'))))
    Assert-Check 'relance : suivi existant garde' ((Read-Text $stateSaas) -match 'MARQUEUR-SUIVI')
    $out = Invoke-Install $sfi @{ Path = $t4; ForceTemplates = $true }
    Assert-Check '-ForceTemplates : modele remis' ((Test-Path $stateSaas) -and ((Read-Text $stateSaas) -notmatch 'MARQUEUR-SUIVI'))

    # Une cible egale a la source, ou parente d'elle, est refusee. Essai sur une copie du
    # script dans un faux kit, dans un processus a part limite a 30 s : sans le refus, le
    # script copierait la source dans elle-meme, sans fin.
    $kit = Join-Path $root 'faux-kit'
    foreach ($d in @('scripts', 'saas-factory', 'web', 'common')) {
        New-Item -ItemType Directory -Force -Path (Join-Path $kit $d) | Out-Null
    }
    Copy-Item -LiteralPath $sfi -Destination (Join-Path $kit 'scripts')
    $fakeSfi = Join-Path $kit 'scripts\install-saas-factory.ps1'
    foreach ($target in @((Join-Path $kit 'saas-factory'), $kit)) {
        $p = Start-Process -FilePath 'powershell.exe' -PassThru -NoNewWindow `
            -RedirectStandardOutput (Join-Path $root 'refus-sortie.txt') `
            -RedirectStandardError (Join-Path $root 'refus-erreur.txt') `
            -ArgumentList ('-NoProfile -ExecutionPolicy Bypass -File "{0}" -Path "{1}"' -f $fakeSfi, $target)
        $null = $p.Handle
        $finished = $p.WaitForExit(30000)
        if (-not $finished) {
            $p.Kill()
            $null = $p.WaitForExit(10000)
        }
        $name = 'cible refusee : ' + (Split-Path $target -Leaf)
        if (-not $finished) {
            $name += ' (script arrete au bout de 30 s : il copie la source dans elle-meme)'
        }
        Assert-Check $name ($finished -and ($p.ExitCode -ne 0) -and (-not (Test-Path (Join-Path $target '.agents'))))
    }

    Write-Host '=== sans Git dans le PATH'
    $env:PATH = (($env:PATH -split ';') | Where-Object { $_ -notmatch '\\Git\\' }) -join ';'
    $env:CLAUDE_CODE_GIT_BASH_PATH = $null
    if (Get-Command git.exe -ErrorAction SilentlyContinue) {
        Write-Host 'SKIP  avertissement Git Bash : git.exe reste trouvable hors d''un dossier Git'
    }
    else {
        $t5 = Join-Path $root 'sans-git'
        $out = Invoke-Install $np @{ Platform = 'web'; Path = $t5 }
        Assert-Check 'avertissement Git Bash' ($out -match 'Git Bash introuvable')
        Assert-Check 'installation faite quand meme' ((Get-Count (Join-Path $t5 '.claude\hooks') '*.sh') -eq $nbHooks)
    }
}
catch {
    $script:fail++
    Write-Host ('FAIL  erreur inattendue : ' + $_.Exception.Message) -ForegroundColor Red
    Write-Host $_.InvocationInfo.PositionMessage
}
finally {
    $env:PATH = $savedPath
    $env:CLAUDE_CODE_GIT_BASH_PATH = $savedGitBash
    if (Test-Path -LiteralPath $root) {
        Remove-Item -LiteralPath $root -Recurse -Force
    }
}

Write-Host ('=== bilan : {0} PASS, {1} FAIL' -f $script:pass, $script:fail)
if ($script:fail -gt 0) {
    exit 1
}
exit 0
