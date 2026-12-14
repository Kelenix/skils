#!/usr/bin/env bash
# Tests des trois contrôles automatiques de hooks/ (règles 13, 14 et 15), avec des entrées
# simulées comme celles de Claude Code. Sous Git Bash, les chemins passent en forme Windows,
# comme Claude Code les envoie ; sous Linux, ils restent en forme POSIX.
# Demande les outils GNU (Linux, Git Bash) pour dater les fichiers : touch -d.
# Usage : bash tests/verrous.sh. Sortie 1 si un test échoue.

racine=$(cd "$(dirname "$0")/.." && pwd) || exit 1
H=$racine/hooks
A=$racine/agents
S=$(mktemp -d) || exit 1
trap 'rm -rf "$S"' EXIT
unset CLAUDE_PROJECT_DIR
pass=0
fail=0

ok() { pass=$((pass + 1)); printf 'PASS  %s\n' "$1"; }
ko() { fail=$((fail + 1)); printf 'FAIL  %s\n' "$1"; }
# verifier <nom> <attendu> <obtenu>
verifier() {
    if [ "$2" = "$3" ]; then
        ok "$1"
    else
        ko "$1 (attendu [$2], obtenu [$3])"
        [ -s "$S/err.txt" ] && sed 's/^/      /' "$S/err.txt"
    fi
}
# contient <nom> <texte> <fichier>
contient() {
    if grep -qF -- "$2" "$3"; then
        ok "$1"
    else
        ko "$1 (absent : $2)"
        sed 's/^/      /' "$3"
    fi
}
# vide <nom> <fichier>
vide() {
    if [ -s "$2" ]; then
        ko "$1 (sortie non vide)"
        sed 's/^/      /' "$2"
    else
        ok "$1"
    fi
}
oui_si() { if "$@"; then echo oui; else echo non; fi; }

# Chemin tel que Claude Code l'envoie : forme Windows sous Git Bash, forme POSIX ailleurs.
if command -v cygpath > /dev/null 2>&1; then
    windows=oui
    natif() { cygpath -w "$1"; }
else
    windows=non
    natif() { printf '%s\n' "$1"; }
fi
# Le même chemin, échappé pour une chaîne JSON.
json() { natif "$1" | sed 's/\\/\\\\/g'; }

# Nom du modèle réservé au choix de l'utilisateur, assemblé ici pour ne pas l'écrire en clair.
F=$(printf 'f%sle' ab)

echo "=== fichiers"
for f in "$H"/*.sh; do
    n=${f##*/}
    if bash -n "$f" 2> "$S/err.txt"; then ok "$n : syntaxe"; else ko "$n : syntaxe"; sed 's/^/      /' "$S/err.txt"; fi
    verifier "$n : sans CR" 0 "$(tr -cd '\r' < "$f" | wc -c | tr -d ' ')"
    verifier "$n : sans BOM" non "$(oui_si grep -q 'ef bb bf' <<< "$(head -c 3 "$f" | od -An -tx1)")"
    verifier "$n : ne nomme pas le modèle réservé" 0 "$(grep -ci -- "$F" "$f")"
done
: > "$S/err.txt"

echo "=== controle-modele.sh"
P="$S/projet é a"
mkdir -p "$P/.claude/agents" "$P/.claude/hooks" "$P/src" "$P/docs" "$P/content/temoignages" "$P/web" "$P/assets"
cp "$A"/*.md "$P/.claude/agents/"
printf -- '---\r\nname: "rapide"\r\ndescription: x\r\nmodel: '"'"'haiku'"'"'   # commentaire\r\n---\r\ncorps\r\n' > "$P/.claude/agents/rapide.md"
printf -- '---\nname: herite\ndescription: x\nmodel: inherit\n---\n' > "$P/.claude/agents/herite.md"
printf -- '---\nname: double\ndescription: x\nmodel: inherit\n---\n' > "$P/.claude/agents/double.md"
printf -- '---\nname: sansmodele\ndescription: x\n---\nmodel: haiku\n' > "$P/.claude/agents/sansmodele.md"
FH="$S/home"
mkdir -p "$FH/.claude/agents"
printf -- '---\nname: perso\ndescription: x\nmodel: sonnet\n---\n' > "$FH/.claude/agents/perso.md"
printf -- '---\nname: double\ndescription: x\nmodel: haiku\n---\n' > "$FH/.claude/agents/double.md"
PN=$(natif "$P")
modele() { printf '%s' "$1" | CLAUDE_PROJECT_DIR="$PN" HOME="$FH" bash "$H/controle-modele.sh" 2> "$S/err.txt"; echo $?; }
ag() { printf '{"session_id":"s","hook_event_name":"PreToolUse","tool_name":"%s","tool_input":{%s},"tool_use_id":"t"}' "$1" "$2"; }
verifier 'Explore sans modèle : refusé' 2 "$(modele "$(ag Agent '"subagent_type":"Explore","description":"d","prompt":"p"')")"
contient 'message de refus' "Contrôle des modèles (règle 15) : l'agent Explore" "$S/err.txt"
verifier 'Explore et haiku : accepté' 0 "$(modele "$(ag Agent '"subagent_type":"Explore","prompt":"p","model":"haiku"')")"
verifier 'sonnet : accepté' 0 "$(modele "$(ag Agent '"prompt":"p","model":"sonnet"')")"
verifier 'opus : accepté' 0 "$(modele "$(ag Agent '"model":"opus","prompt":"p"')")"
verifier 'modèle réservé : refusé' 2 "$(modele "$(ag Agent "\"subagent_type\":\"executant\",\"model\":\"$F\"")")"
contient 'le refus cite le modèle demandé' "le modèle \"$F\" n'est pas autorisé" "$S/err.txt"
verifier 'identifiant complet du modèle réservé : refusé' 2 "$(modele "$(ag Agent "\"model\":\"claude-$F-5-2\"")")"
verifier 'best : refusé' 2 "$(modele "$(ag Agent '"model":"best"')")"
verifier 'inherit : refusé' 2 "$(modele "$(ag Agent '"model":"inherit"')")"
verifier 'default : refusé' 2 "$(modele "$(ag Agent '"model":"default"')")"
verifier 'identifiant opus complet : refusé' 2 "$(modele "$(ag Agent '"model":"claude-opus-5-5"')")"
verifier 'Sonnet avec majuscule : refusé' 2 "$(modele "$(ag Agent '"model":"Sonnet"')")"
verifier 'eclaireur sans modèle (fiche haiku) : accepté' 0 "$(modele "$(ag Agent '"subagent_type":"eclaireur","prompt":"p"')")"
verifier 'expert sans modèle (fiche opus) : accepté' 0 "$(modele "$(ag Agent '"subagent_type":"expert","prompt":"p"')")"
verifier 'executant et haiku : accepté' 0 "$(modele "$(ag Agent '"subagent_type":"executant","model":"haiku"')")"
verifier 'fiche en CRLF, valeurs entre guillemets, commentaire : accepté' 0 "$(modele "$(ag Agent '"subagent_type":"rapide"')")"
verifier 'fiche model: inherit : refusé' 2 "$(modele "$(ag Agent '"subagent_type":"herite"')")"
contient 'le refus nomme la fiche' "la fiche de l'agent herite" "$S/err.txt"
verifier 'model hors du frontmatter : refusé' 2 "$(modele "$(ag Agent '"subagent_type":"sansmodele"')")"
verifier 'sans type ni modèle : refusé' 2 "$(modele "$(ag Agent '"prompt":"p"')")"
contient 'le refus nomme general-purpose' "l'agent general-purpose" "$S/err.txt"
verifier 'fork sans modèle : refusé' 2 "$(modele "$(ag Agent '"subagent_type":"fork","prompt":"p"')")"
verifier 'fork et opus : refusé' 2 "$(modele "$(ag Agent '"subagent_type":"fork","model":"opus"')")"
contient 'refus du fork' 'le fork tourne toujours' "$S/err.txt"
verifier 'TaskCreate : ignoré' 0 "$(modele "$(ag TaskCreate '"subject":"x"')")"
verifier 'Bash : ignoré' 0 "$(modele "$(ag Bash '"command":"ls"')")"
verifier 'ancien nom Task, Explore sans modèle : refusé' 2 "$(modele "$(ag Task '"subagent_type":"Explore"')")"
verifier 'brief qui contient \"model\" échappé, et sonnet : accepté' 0 "$(modele "$(ag Agent "\"prompt\":\"utilise {\\\"model\\\": \\\"$F\\\"} et $F\",\"model\":\"sonnet\"")")"
verifier 'brief qui contient \"model\" échappé, eclaireur : accepté' 0 "$(modele "$(ag Agent "\"prompt\":\"{\\\"model\\\": \\\"$F\\\"}\",\"subagent_type\":\"eclaireur\"")")"
verifier 'JSON sur plusieurs lignes : accepté' 0 "$(modele $'{\n  "tool_name": "Agent",\n  "tool_input": {\n    "subagent_type": "Explore",\n    "model": "haiku"\n  }\n}')"
verifier "agent de l'utilisateur (sonnet) : accepté" 0 "$(modele "$(ag Agent '"subagent_type":"perso"')")"
verifier "fiche du projet prioritaire sur celle de l'utilisateur : refusé" 2 "$(modele "$(ag Agent '"subagent_type":"double"')")"
verifier 'entrée vide : ignorée' 0 "$(modele '')"
verifier 'sans CLAUDE_PROJECT_DIR, depuis le projet : accepté' 0 "$(cd "$P" && printf '%s' "$(ag Agent '"subagent_type":"eclaireur"')" | HOME="$FH" bash "$H/controle-modele.sh" 2> "$S/err.txt"; echo $?)"

echo "=== controle-finition.sh"
D=$'\xe2\x80\x94'
finition() {
    printf '{"session_id":"s","hook_event_name":"PostToolUse","tool_name":"%s","tool_input":{"file_path":"%s","content":"x"},"tool_response":{"filePath":"y"}}' "${3:-Write}" "$(json "$1")" |
        CLAUDE_PROJECT_DIR="${2:-$PN}" bash "$H/controle-finition.sh" 2> "$S/err.txt"
    echo $?
}
printf 'ligne un\nligne deux %s fin\n' "$D" > "$P/src/a.ts"
verifier 'tiret long : signalé' 2 "$(finition "$P/src/a.ts")"
contient 'message : titre et chemin relatif' 'Contrôle de finition (règle 13) : 1 caractère(s) à remplacer dans src/a.ts' "$S/err.txt"
contient 'message : numéro de ligne' "  ligne 2 : $D" "$S/err.txt"
contient "message : fichier d'exceptions" 'finition-exceptions.txt' "$S/err.txt"
printf 'é à ç œ \xc2\xab \xc2\xbb \xe2\x80\xa6 \xe2\x80\x92 \xe2\x80\x95 \xe2\x80\xa3 \xe2\x80\xaf \xe2\x86\x8f \xe2\x88\x80 \xe2\x97\xbf \xe2\x9f\x80 \xe2\xab\xbf \xe2\xb0\x80 \xf0\x9f\xac\x80 \xf0\x9e\xbf\xbf -> "x" '"'"'y'"'"'\n' > "$P/src/propre.ts"
verifier 'accents, guillemets français, bornes hors liste : rien' 0 "$(finition "$P/src/propre.ts")"
printf '\xe2\x80\x93\n\xe2\x80\x94\n\xe2\x80\x98\n\xe2\x80\x99\n\xe2\x80\x9c\n\xe2\x80\x9d\n\xe2\x80\xa2\n\xe2\x86\x90\n\xe2\x87\xbf\n\xe2\x98\x80\n\xe2\x9e\xbf\n\xe2\xac\x80\n\xe2\xaf\xbf\n\xf0\x9f\x80\x80\n\xf0\x9f\xab\xbf\n\xf0\x9f\x9a\x80\n' > "$P/src/tous.md"
verifier 'les 16 caractères de la liste : signalés' 2 "$(finition "$P/src/tous.md")"
contient 'compte exact' ': 16 caractère(s)' "$S/err.txt"
contient 'au plus 10 lignes, puis le reste' '  et 6 autre(s)' "$S/err.txt"
verifier 'outil Edit : signalé' 2 "$(finition "$P/src/a.ts" "$PN" Edit)"
printf 'x %s\n' "$D" > "$S/dehors.md"
verifier 'fichier hors du projet : ignoré' 0 "$(finition "$S/dehors.md")"
for f in INTAKE.md CLAUDE.md AGENTS.md .claude/notes.md web/package-lock.json Cargo.lock assets/logo.svg; do
    printf 'x %s\n' "$D" > "$P/$f"
    verifier "exclusion de la règle 13 : $f" 0 "$(finition "$P/$f")"
done
printf 'x %s\n' "$D" > "$P/docs/INTAKE.md"
verifier 'INTAKE.md hors de la racine : signalé' 2 "$(finition "$P/docs/INTAKE.md")"
printf '# commentaire\r\n\r\ncontent/*\r\n  docs/citations.md  \r\n' > "$P/.claude/hooks/finition-exceptions.txt"
printf 'x %s\n' "$D" > "$P/content/temoignages/a.md"
printf 'x %s\n' "$D" > "$P/docs/citations.md"
printf 'x %s\n' "$D" > "$P/docs/autre.md"
verifier 'exception content/* (sous-dossier, liste en CRLF) : ignoré' 0 "$(finition "$P/content/temoignages/a.md")"
verifier "exception entourée d'espaces : ignoré" 0 "$(finition "$P/docs/citations.md")"
verifier 'fichier hors des exceptions : signalé' 2 "$(finition "$P/docs/autre.md")"
printf 'a\r\nb\r\nc %s\r\n' "$D" > "$P/src/crlf.ts"
verifier 'fichier en CRLF : signalé' 2 "$(finition "$P/src/crlf.ts")"
contient 'fichier en CRLF : bonne ligne' '  ligne 3 :' "$S/err.txt"
printf 'a %s\nb\n' "$D" > "$P/src/bin.dat"
printf 'z\0z\n' >> "$P/src/bin.dat"
verifier 'fichier binaire : ignoré' 0 "$(finition "$P/src/bin.dat")"
verifier 'fichier absent : ignoré' 0 "$(finition "$P/src/absent.ts")"
if [ "$windows" = oui ]; then
    PNm=$(printf '%s' "${PN:0:1}" | tr '[:upper:]' '[:lower:]')${PN:1}
    verifier 'lettre de lecteur en minuscule : signalé' 2 "$(finition "$P/src/a.ts" "$PNm")"
    contient 'lettre de lecteur : chemin relatif' 'dans src/a.ts' "$S/err.txt"
    verifier 'chemin JSON en barres obliques : signalé' 2 "$(printf '{"tool_name":"Write","tool_input":{"file_path":"%s"}}' "$(cygpath -m "$P/src/a.ts")" | CLAUDE_PROJECT_DIR="$PN" bash "$H/controle-finition.sh" 2> "$S/err.txt"; echo $?)"
fi
verifier 'entrée vide : ignorée' 0 "$(printf '' | CLAUDE_PROJECT_DIR="$PN" bash "$H/controle-finition.sh" 2> /dev/null; echo $?)"
x=$(head -c 1000000 /dev/zero | tr '\0' x)
printf '{"session_id":"s","hook_event_name":"PostToolUse","tool_name":"Write","tool_input":{"file_path":"%s","content":"%s"},"tool_response":{"filePath":"%s","content":"%s"}}' "$(json "$P/src/a.ts")" "$x" "$(json "$P/src/a.ts")" "$x" > "$S/gros.json"
unset x
debut=$SECONDS
r=$(CLAUDE_PROJECT_DIR="$PN" bash "$H/controle-finition.sh" < "$S/gros.json" 2> /dev/null; echo $?)
duree=$((SECONDS - debut))
verifier 'entrée de 2 Mo : signalé' 2 "$r"
verifier "entrée de 2 Mo : moins de 10 s (Claude Code coupe à 15 s, mesuré : $duree s)" oui "$(oui_si [ "$duree" -lt 10 ])"

echo "=== rappel-suivi.sh"
R="$S/suivi é"
mkdir -p "$R/src" "$R/node_modules/x" "$R/.git" "$R/.claude" "$R/dist" "$S/tmp"
RN=$(natif "$R")
# suivi <debut|fin> [entrée JSON] : le repère du tour va dans $S/tmp, rien ne reste ailleurs.
suivi() {
    local entree='{}'
    [ $# -ge 2 ] && entree=$2
    printf '%s' "$entree" | CLAUDE_PROJECT_DIR="$RN" TMPDIR="$S/tmp" bash "$H/rappel-suivi.sh" "$1" > "$S/out.txt" 2> "$S/err.txt"
    echo $?
}
vieux() { find "$R" -type f -exec touch -d '-300 seconds' {} +; }
# La raison ne contient ni guillemet, ni barre oblique inverse, ni caractère de contrôle : une
# seule ligne de cette forme est donc un JSON valide.
json_ok() {
    local re='^\{"decision":"block","reason":"[^"\\[:cntrl:]]*"\}$' sortie
    sortie=$(cat "$S/out.txt")
    if [[ $sortie =~ $re && $sortie == *'règle 14'* ]]; then echo oui; else echo non; fi
}
verifier 'début sans PROJECT_STATE.md : code 0' 0 "$(suivi debut)"
M=$(ls "$S/tmp"/claude-suivi-* 2> /dev/null | head -n 1)
verifier 'début : repère créé dans le dossier temporaire' oui "$(oui_si [ -f "$M" ])"
echo 'x' > "$R/src/a.ts"
verifier 'fin sans PROJECT_STATE.md : code 0' 0 "$(suivi fin)"
vide 'fin sans PROJECT_STATE.md : rien' "$S/out.txt"
echo '# etat' > "$R/PROJECT_STATE.md"
vieux
touch -d '-120 seconds' "$R/PROJECT_STATE.md"
suivi debut > /dev/null
touch -d '-60 seconds' "$M"
touch "$R/src/a.ts"
verifier 'fichier modifié après le suivi : code 0' 0 "$(suivi fin)"
contient 'decision block' '"decision":"block"' "$S/out.txt"
contient 'cite le fichier' 'src/a.ts' "$S/out.txt"
verifier 'une ligne de JSON valide, accents intacts' oui "$(json_ok)"
suivi fin > /dev/null
vide 'une seule fois par tour' "$S/out.txt"
vieux
touch -d '-60 seconds' "$M"
touch "$R/src/b.ts"
suivi fin '{"session_id":"s","stop_hook_active":true}' > /dev/null
vide 'stop_hook_active true : rien' "$S/out.txt"
suivi fin '{"stop_hook_active": true}' > /dev/null
vide 'stop_hook_active true, avec espace : rien' "$S/out.txt"
vieux
touch -d '-60 seconds' "$M"
touch -d '-30 seconds' "$R/src/c.ts"
touch -d '-10 seconds' "$R/PROJECT_STATE.md"
suivi fin > /dev/null
vide 'suivi mis à jour après le code : rien' "$S/out.txt"
vieux
touch -d '-60 seconds' "$M"
touch -d '-120 seconds' "$R/PROJECT_STATE.md"
touch "$R/node_modules/x/i.js" "$R/.git/HEAD" "$R/.claude/s.json" "$R/dist/o.js" "$R/app.log" "$R/DECISION_LOG.md" "$R/CLAUDE.md"
suivi fin > /dev/null
vide 'dossiers et fichiers exclus : rien' "$S/out.txt"
rm -f "$M"
vieux
touch -d '-120 seconds' "$R/PROJECT_STATE.md"
touch "$R/src/d.ts"
suivi fin > /dev/null
vide 'sans début de tour : rien' "$S/out.txt"
suivi debut > /dev/null
vieux
touch -d '-60 seconds' "$M"
touch -d '-120 seconds' "$R/PROJECT_STATE.md"
touch "$R/src/fichier é 1.ts"
suivi fin > /dev/null
verifier 'nom avec espace et accent : JSON valide' oui "$(json_ok)"
contient 'nom avec espace et accent : cité' 'fichier é 1.ts' "$S/out.txt"
vieux
touch -d '-60 seconds' "$M"
touch -d '-120 seconds' "$R/PROJECT_STATE.md"
touch "$R/src/1.ts" "$R/src/2.ts" "$R/src/3.ts" "$R/src/4.ts" "$R/src/5.ts"
suivi fin > /dev/null
sortie=$(cat "$S/out.txt")
liste=${sortie#*PROJECT_STATE.md (}
liste=${liste%%)*}
virgules=${liste//[^,]/}
verifier 'au plus 3 fichiers cités' 2 "${#virgules}"
L="$S/$(printf 'un-dossier-au-nom-tres-long-numero-%s/' 1 2 3 4)fin"
mkdir -p "$L/src" "$S/tmp2"
echo '# etat' > "$L/PROJECT_STATE.md"
LN=$(natif "$L")
lsuivi() { printf '{}' | CLAUDE_PROJECT_DIR="$LN" TMPDIR="$S/tmp2" bash "$H/rappel-suivi.sh" "$1" > "$S/out.txt" 2> /dev/null; }
touch -d '-120 seconds' "$L/PROJECT_STATE.md"
lsuivi debut
ML=$(ls "$S/tmp2"/claude-suivi-* 2> /dev/null | head -n 1)
touch -d '-60 seconds' "$ML"
touch "$L/src/x.ts"
lsuivi fin
contient 'chemin de projet très long : rappel' 'src/x.ts' "$S/out.txt"
base=${ML##*/}
verifier 'chemin de projet très long : nom du repère raccourci' oui "$(oui_si [ "${#base}" -le 140 ])"

echo "=== bilan : $pass PASS, $fail FAIL"
[ "$fail" -eq 0 ]
