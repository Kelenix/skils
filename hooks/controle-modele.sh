#!/usr/bin/env bash
# Contrôle du modèle des sous-agents (règle 15 : .claude/skills/common/15-delegation-and-models.md).
# Claude Code le lance avant chaque lancement de sous-agent (hook PreToolUse sur Agent|Task).
# L'appel passe seulement si le sous-agent tourne sur haiku, sonnet ou opus :
#   - paramètre model de l'appel égal à l'un de ces trois alias ;
#   - sans paramètre model, fiche de l'agent (.claude/agents du projet, sinon de l'utilisateur)
#     dont le champ model vaut l'un de ces trois alias.
# Le fork est toujours refusé : il tourne sur le modèle de la session, paramètre model ou non.
# Refus : sortie 2 ; Claude lit le motif et la marche à suivre sur la sortie d'erreur.

entree=$(cat)

# valeur <clé> <texte> : première valeur texte de cette clé JSON, dans REPLY.
valeur() {
    local motif="\"$1\"[[:space:]]*:[[:space:]]*\"(([^\"\\\\]|\\\\.)*)\""
    REPLY=
    if [[ $2 =~ $motif ]]; then
        REPLY=${BASH_REMATCH[1]}
    fi
}

# net <texte> : sans commentaire, sans espaces ni guillemets autour, dans REPLY.
net() {
    REPLY=${1%%#*}
    REPLY=${REPLY#"${REPLY%%[![:space:]]*}"}
    REPLY=${REPLY%"${REPLY##*[![:space:]]}"}
    REPLY=${REPLY#[\"\']}
    REPLY=${REPLY%[\"\']}
}

# fiche <fichier> : champs name et model du frontmatter, dans nom et fixe.
fiche() {
    local ligne n=0
    nom=
    fixe=
    while IFS= read -r ligne || [ -n "$ligne" ]; do
        ligne=${ligne%$'\r'}
        n=$((n + 1))
        if [ "$ligne" = --- ]; then
            [ "$n" -eq 1 ] && continue
            return
        fi
        [ "$n" -eq 1 ] && return
        case $ligne in
            name:*) net "${ligne#name:}"; nom=$REPLY ;;
            model:*) net "${ligne#model:}"; fixe=$REPLY ;;
        esac
    done < "$1"
}

refuser() {
    printf 'Contrôle des modèles (règle 15) : %s\n' "$1" >&2
    exit 2
}

valeur tool_name "$entree"
case $REPLY in
    Agent|Task) ;;
    *) exit 0 ;;
esac

parametres=${entree#*'"tool_input"'}
valeur subagent_type "$parametres"
type=${REPLY:-general-purpose}
valeur model "$parametres"
modele=$REPLY

if [ "$type" = fork ]; then
    refuser "le fork tourne toujours sur le modèle de la session, paramètre model ou non. Confie le lot à un sous-agent lancé avec model: haiku, sonnet ou opus."
fi

if [ -n "$modele" ]; then
    case $modele in
        haiku|sonnet|opus) exit 0 ;;
    esac
    refuser "le modèle \"$modele\" n'est pas autorisé pour un sous-agent. Relance l'appel avec model: haiku, sonnet ou opus, selon la difficulté du lot."
fi

bs='\'
racine=${CLAUDE_PROJECT_DIR:-$PWD}
racine=${racine//"$bs"//}
for dossier in "$racine/.claude/agents" "$HOME/.claude/agents"; do
    for f in "$dossier"/*.md; do
        [ -f "$f" ] || continue
        fiche "$f"
        [ "$nom" = "$type" ] || continue
        case $fixe in
            haiku|sonnet|opus) exit 0 ;;
        esac
        refuser "la fiche de l'agent $type ne fixe pas haiku, sonnet ou opus. Passe model: haiku, sonnet ou opus dans l'appel."
    done
done

refuser "l'agent $type n'a pas de modèle fixé et prendrait celui de la session. Relance l'appel avec model: haiku, sonnet ou opus (haiku pour explorer), ou confie le lot à eclaireur, executant, verificateur ou expert."
