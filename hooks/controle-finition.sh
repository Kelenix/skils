#!/usr/bin/env bash
# Contrôle de finition (règle 13 : .claude/skills/common/13-anti-ai-slop.md).
# Claude Code le lance après chaque fichier écrit ou modifié (hook PostToolUse sur
# Write|Edit|MultiEdit). Il signale les caractères qu'un clavier ne tape pas : tirets longs,
# apostrophes et guillemets courbes, puces, flèches, symboles et emojis.
# Sortie 2 : Claude reçoit la liste et corrige. Sortie 0 : rien à signaler.
# Portée : les fichiers du projet, moins les exclusions du scan de la règle 13 (INTAKE.md,
# CLAUDE.md, AGENTS.md, .claude/, .agents/, lockfiles, SVG) et les motifs listés dans
# .claude/hooks/finition-exceptions.txt.

entree=$(cat)
bs='\'

# Chemin du fichier, tel que Claude Code l'envoie en JSON ; sous Windows, \\ devient /.
motif='"file_path"[[:space:]]*:[[:space:]]*"(([^"\\]|\\.)*)"'
[[ $entree =~ $motif ]] || exit 0
chemin=${BASH_REMATCH[1]//"$bs$bs"//}
[ -f "$chemin" ] || exit 0

racine=${CLAUDE_PROJECT_DIR:-$PWD}
racine=${racine//"$bs"//}
racine=${racine%/}
case $chemin in
    "$racine"/*) relatif=${chemin#"$racine"/} ;;
    *)
        # Même dossier écrit avec une autre casse (lettre de lecteur sous Windows) ?
        r=$(printf '%s' "$racine" | tr '[:upper:]' '[:lower:]')
        c=$(printf '%s' "$chemin" | tr '[:upper:]' '[:lower:]')
        case $c in
            "$r"/*) relatif=${chemin:${#racine}+1} ;;
            *) exit 0 ;;
        esac
        ;;
esac

case $relatif in
    INTAKE.md|CLAUDE.md|AGENTS.md|.claude/*|.agents/*|*.lock|*-lock.*|*.svg) exit 0 ;;
esac

exceptions=$racine/.claude/hooks/finition-exceptions.txt
if [ -f "$exceptions" ]; then
    while IFS= read -r ligne || [ -n "$ligne" ]; do
        ligne=${ligne%$'\r'}
        ligne=${ligne#"${ligne%%[![:space:]]*}"}
        ligne=${ligne%"${ligne##*[![:space:]]}"}
        case $ligne in
            ''|'#'*) continue ;;
        esac
        case $relatif in
            $ligne) exit 0 ;;
        esac
    done < "$exceptions"
fi

# Même liste que le scan de la règle 13 (U+2013, U+2014, U+2018, U+2019, U+201C, U+201D,
# U+2022, U+2190 à U+21FF, U+2600 à U+27BF, U+2B00 à U+2BFF, U+1F000 à U+1FAFF), écrite en
# octets UTF-8 pour fonctionner avec tous les grep (GNU ou BSD).
interdits=$'\xe2\x80[\x93\x94\x98\x99\x9c\x9d\xa2]|\xe2\x86[\x90-\xbf]|\xe2\x87[\x80-\xbf]|\xe2[\x98-\x9e][\x80-\xbf]|\xe2[\xac-\xaf][\x80-\xbf]|\xf0\x9f[\x80-\xab][\x80-\xbf]'
trouves=$(LC_ALL=C grep -InoE -- "$interdits" "$chemin" 2>/dev/null)
[ -n "$trouves" ] || exit 0

total=0
liste=
while IFS= read -r t; do
    total=$((total + 1))
    if [ "$total" -le 10 ]; then
        liste="$liste  ligne ${t%%:*} : ${t#*:}"$'\n'
    fi
done <<< "$trouves"

{
    printf 'Contrôle de finition (règle 13) : %s caractère(s) à remplacer dans %s\n' "$total" "$relatif"
    printf '%s' "$liste"
    if [ "$total" -gt 10 ]; then
        printf '  et %s autre(s)\n' "$((total - 10))"
    fi
    printf '%s\n' "Remplace-les par leur équivalent au clavier (règle 13, section 1) : ponctuation ou tiret simple, apostrophe et guillemets droits, \"->\", liste Markdown, ou rien."
    printf '%s\n' "Si le texte l'exige (citation, langue étrangère, contenu fourni par le client), garde-le : ajoute son chemin à .claude/hooks/finition-exceptions.txt et note-le dans DECISION_LOG.md."
} >&2
exit 2
