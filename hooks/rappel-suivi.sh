#!/usr/bin/env bash
# Rappel de suivi (règle 14 : .claude/skills/common/14-live-tracking.md).
#   debut : hook UserPromptSubmit, note l'heure du début du tour.
#   fin   : hook Stop. Si des fichiers du projet ont changé pendant le tour, après la dernière
#           mise à jour de PROJECT_STATE.md, Claude reprend la main une fois : il met le suivi
#           à jour, ou dit qu'il reste exact. Sans PROJECT_STATE.md, rien n'est demandé.

cd "${CLAUDE_PROJECT_DIR:-.}" 2>/dev/null || exit 0
nom=${PWD//[^A-Za-z0-9]/_}
if [ "${#nom}" -gt 120 ]; then
    nom=${nom: -120}
fi
repere="${TMPDIR:-/tmp}/claude-suivi-$nom"

if [ "${1:-fin}" = debut ]; then
    : > "$repere" 2>/dev/null
    exit 0
fi

entree=$(cat)
case $entree in
    *'"stop_hook_active":true'*|*'"stop_hook_active": true'*) exit 0 ;;
esac
[ -f PROJECT_STATE.md ] && [ -f "$repere" ] || exit 0

reference=PROJECT_STATE.md
if [ "$repere" -nt PROJECT_STATE.md ]; then
    reference=$repere
fi

changes=$(find . \( -name .git -o -name .claude -o -name .agents -o -name node_modules \
        -o -name .dart_tool -o -name build -o -name dist -o -name out -o -name target \
        -o -name .next -o -name .nuxt -o -name .svelte-kit -o -name .turbo -o -name .cache \
        -o -name .expo -o -name coverage -o -name test-results -o -name playwright-report \
        -o -name .venv -o -name venv -o -name __pycache__ -o -name .pytest_cache \
        -o -name Pods -o -name .gradle -o -name .idea -o -name .vscode \) -prune \
    -o -type f -newer "$reference" ! -name PROJECT_STATE.md ! -name DECISION_LOG.md \
        ! -name INTAKE.md ! -name CLAUDE.md ! -name AGENTS.md ! -name '*.log' \
        ! -name '*.tsbuildinfo' ! -name .eslintcache ! -name .DS_Store \
    -print 2>/dev/null | head -n 3)
[ -n "$changes" ] || exit 0
: > "$repere"

# Liste lisible et sûre en JSON : "a, b, c", sans guillemet, barre oblique inverse ni contrôle.
sep=$'\n./'
changes=${changes#./}
changes=${changes//"$sep"/, }
changes=${changes//[[:cntrl:]\"\\]/ }

message="Suivi (règle 14) : des fichiers ont changé pendant ce tour, après la dernière mise à jour de PROJECT_STATE.md ($changes). Si l'état d'un lot, l'avancement ou la prochaine action a changé, mets PROJECT_STATE.md à jour. Sinon, dis seulement qu'il reste exact."
printf '{"decision":"block","reason":"%s"}\n' "$message"
exit 0
