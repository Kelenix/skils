#!/usr/bin/env bash
# Contrôle de cohérence du kit : caractères de la règle 13, références entre fichiers, code
# couleur des diagrammes, modèles des trois plateformes, fiches d'agents et de skills, fins de
# ligne et encodage. Porte sur les fichiers suivis par git et sur les nouveaux fichiers pas
# encore ajoutés (les fichiers ignorés par git sont laissés de côté).
# Usage : bash tests/coherence.sh. Sortie 1 si un contrôle échoue.

racine=$(cd "$(dirname "$0")/.." && pwd) || exit 1
cd "$racine" || exit 1
# Lecture octet par octet : en locale UTF-8, grep prendrait un fichier mal encodé pour un
# binaire et n'en afficherait plus les lignes.
export LC_ALL=C
pass=0
fail=0
ok() { pass=$((pass + 1)); printf 'PASS  %s\n' "$1"; }
ko() { fail=$((fail + 1)); printf 'FAIL  %s\n' "$1"; }
# Chaque section affiche ses échecs un par un, ou un seul PASS quand elle n'en a aucun.
section() { echo "=== $1"; avant=$fail; }
bilan_section() { [ "$fail" -eq "$avant" ] && ok "$1"; }

fichiers=()
while IFS= read -r -d '' f; do
    [ -f "$f" ] && fichiers+=("$f")
done < <(git ls-files -z --cached --others --exclude-standard 2> /dev/null)
if [ ${#fichiers[@]} -eq 0 ]; then
    echo 'FAIL  aucun fichier trouvé : lancer le test depuis un clone git du kit'
    exit 1
fi
md=()
declare -A noms
for f in "${fichiers[@]}"; do
    noms[${f##*/}]=1
    case $f in *.md) md+=("$f") ;; esac
done

# connu <nom> : un fichier du kit porte ce nom ; le nom peut contenir le joker *.
connu() {
    local n
    if [[ $1 == *'*'* ]]; then
        for n in "${!noms[@]}"; do
            # shellcheck disable=SC2053
            [[ $n == $1 ]] && return 0
        done
        return 1
    fi
    [ -n "${noms[$1]}" ]
}
# decouper <ligne de grep -Hn> : remplit f, l et texte.
decouper() {
    f=${1%%:*}
    local reste=${1#*:}
    l=${reste%%:*}
    texte=${reste#*:}
}
# frontmatter <fichier> : les lignes entre le --- de la première ligne et le --- suivant.
frontmatter() { tr -d '\r' < "$1" | awk 'NR == 1 { if ($0 != "---") exit; next } /^---$/ { exit } { print }'; }
# champ <clé> <frontmatter> : la valeur, sans guillemets ni commentaire.
champ() {
    local re="^$1:[[:space:]]*[\"']?([A-Za-z0-9._-]+)" ligne
    while IFS= read -r ligne; do
        if [[ $ligne =~ $re ]]; then
            printf '%s' "${BASH_REMATCH[1]}"
            return
        fi
    done <<< "$2"
}
bom() { [ "$(head -c 3 "$1" | od -An -tx1 | tr -d ' \n')" = efbbbf ]; }

section "règle 13 : caractères qu'un clavier ne tape pas"
# Le motif est celui du contrôle de finition : une seule liste à tenir à jour.
ligne=$(grep -m 1 '^interdits=' hooks/controle-finition.sh)
brut=${ligne#interdits=\$\'}
brut=${brut%\'}
if [ -z "$brut" ] || [ "$brut" = "$ligne" ]; then
    ko 'motif introuvable dans hooks/controle-finition.sh (variable interdits)'
else
    printf -v motif '%b' "$brut"
    while IFS= read -r t; do
        ko "$t : caractère interdit par la règle 13"
    done < <(LC_ALL=C grep -HInoE -- "$motif" "${fichiers[@]}" | cut -d: -f1,2 | sort -u)
fi
bilan_section "aucun dans les ${#fichiers[@]} fichiers"

section 'références entre fichiers'
n=0
while IFS= read -r ligne; do
    decouper "$ligne"
    nom=${texte:2:-2}
    n=$((n + 1))
    [ -f "common/$nom.md" ] || ko "$f:$l : [[$nom]] ne renvoie à aucune règle de common/"
done < <(grep -HonE '\[\[[A-Za-z0-9._-]+\]\]' -- "${md[@]}")
# Fichiers que les projets créent : le kit les cite, ils n'existent pas dans le kit.
projet=' CHANGELOG.md CHANGES.md IMPLEMENTATION_NOTES.md SUMMARY.md PULL_REQUEST_TEMPLATE.md ci.yml pubspec.yaml robots.txt settings.json '
while IFS= read -r ligne; do
    decouper "$ligne"
    ref=${texte:1:-1}
    ref=${ref//\\//}
    case $ref in
        *'<'* | *'>'* | *'$'* | *'://'* | docs/* | ./docs/*) continue ;;
    esac
    base=${ref##*/}
    [[ $projet == *" $base "* ]] && continue
    n=$((n + 1))
    connu "$base" || ko "$f:$l : \`$ref\` ne correspond à aucun fichier du kit"
done < <(grep -HonE '`[^`[:space:]]+\.(md|sh|ps1|json|txt|ya?ml)`' -- "${md[@]}")
while IFS= read -r ligne; do
    decouper "$ligne"
    ref=${texte:1:-1}
    n=$((n + 1))
    connu "$ref.md" || ko "$f:$l : \`$ref\` ne correspond à aucun rôle ni à aucune règle"
done < <(grep -HonE '`[0-9]{2}-[a-z0-9*-]+`' -- "${md[@]}")
while IFS= read -r ligne; do
    decouper "$ligne"
    cible=${texte:2:-1}
    case $cible in http://* | https://* | mailto:* | '#'*) continue ;; esac
    cible=${cible%%#*}
    case $f in */*) dossier=${f%/*} ;; *) dossier=. ;; esac
    n=$((n + 1))
    [ -e "$dossier/$cible" ] || ko "$f:$l : le lien ($cible) mène à un fichier absent"
done < <(grep -HonE '\]\([^)[:space:]]+\)' -- "${md[@]}")
bilan_section "$n références, toutes résolues"

section 'code couleur des diagrammes'
# Une seule définition par classe dans tout le kit. La règle 14 fait foi pour les états
# qu'elle définit ; une classe de mise en page (groupe, titre) suit sa première définition.
legende=common/14-live-tracking.md
declare -A couleur origine
while IFS= read -r ligne; do
    nom=${ligne#classDef }
    nom=${nom%% *}
    def=${ligne#classDef "$nom" }
    if [ -n "${couleur[$nom]}" ] && [ "${couleur[$nom]}" != "$def" ]; then
        ko "$legende : deux définitions pour la classe $nom"
    fi
    couleur[$nom]=$def
    origine[$nom]=$legende
done < <(grep -oE 'classDef [A-Za-z]+ .*' "$legende" | sed -E 's/[[:space:];]+$//' | sort -u)
[ ${#couleur[@]} -gt 0 ] || ko "$legende : aucune classDef, le code couleur n'a plus de référence"
n=0
while IFS= read -r ligne; do
    decouper "$ligne"
    nom=${texte#classDef }
    nom=${nom%% *}
    def=${texte#classDef "$nom" }
    n=$((n + 1))
    if [ -z "${couleur[$nom]}" ]; then
        couleur[$nom]=$def
        origine[$nom]=$f:$l
    elif [ "${couleur[$nom]}" != "$def" ]; then
        ko "$f:$l : la classe $nom diffère de sa définition dans ${origine[$nom]}"
    fi
done < <(grep -HonE 'classDef [A-Za-z]+ .*' -- "${md[@]}" | sed -E 's/[[:space:];]+$//')
bilan_section "$n définitions, une seule par classe (${#couleur[@]} classes, états selon $legende)"

section 'modèles des trois plateformes'
for p in mobile desktop; do
    autres=$(diff <(tr -d '\r' < web/templates/PROJECT_STATE.md) <(tr -d '\r' < "$p/templates/PROJECT_STATE.md") |
        grep '^[<>]' | grep -cvE 'P[56]\["')
    [ "$autres" -eq 0 ] || ko "PROJECT_STATE.md : web et $p diffèrent hors des phases 5 et 6 ($autres lignes)"
done
preferences() { tr -d '\r' < "$1/templates/INTAKE.md" | awk '/^## / { s = /Préférences de décision/; next } s'; }
reference=$(preferences web)
[ -n "$reference" ] || ko 'web/templates/INTAKE.md : section "Préférences de décision" introuvable'
for p in mobile desktop; do
    [ "$(preferences "$p")" = "$reference" ] || ko "INTAKE.md : préférences de décision différentes entre web et $p"
done
numeros() { printf '%s\n' "$1"/skills/[0-9][0-9]-*.md | sed -E 's#.*/([0-9]{2})-[^/]*$#\1#' | tr '\n' ' '; }
reference=$(numeros web)
for p in mobile desktop; do
    [ "$(numeros "$p")" = "$reference" ] || ko "$p/skills : numéros des rôles différents de web/skills"
done
bilan_section "tableau de bord, préférences de l'INTAKE et numéros des rôles alignés"

section "fiches d'agents et skills"
for f in agents/*.md; do
    fm=$(frontmatter "$f")
    if [ -z "$fm" ]; then
        ko "$f : pas de frontmatter (--- en première ligne, sans BOM)"
        continue
    fi
    attendu=${f##*/}
    [ "$(champ name "$fm")" = "${attendu%.md}" ] || ko "$f : name différent du nom du fichier"
    grep -q '^description:' <<< "$fm" || ko "$f : description absente"
    case $(champ model "$fm") in
        haiku | sonnet | opus) ;;
        *) ko "$f : model doit valoir haiku, sonnet ou opus (règle 15)" ;;
    esac
done
for f in */SKILL.md; do
    fm=$(frontmatter "$f")
    if [ -z "$fm" ]; then
        ko "$f : pas de frontmatter (--- en première ligne, sans BOM)"
        continue
    fi
    [ -n "$(champ name "$fm")" ] || ko "$f : name absent"
    grep -q '^description:' <<< "$fm" || ko "$f : description absente"
done
bilan_section 'frontmatter complet, modèle des agents parmi haiku, sonnet et opus'

section 'fins de ligne et encodage'
for f in "${fichiers[@]}"; do
    case $f in
        *.sh)
            # -U : sous Windows, grep retire sinon les CR d'un fichier texte avant de chercher.
            LC_ALL=C grep -qU $'\r' "$f" && ko "$f : fins de ligne CRLF, que bash refuse"
            bom "$f" && ko "$f : BOM en tête, que bash refuse"
            ;;
        *.ps1)
            if LC_ALL=C grep -q $'[\x80-\xff]' "$f" && ! bom "$f"; then
                ko "$f : accents sans BOM, que Windows PowerShell 5.1 lit mal"
            fi
            ;;
    esac
done
bilan_section 'scripts bash en LF sans BOM, scripts PowerShell accentués avec BOM'

echo "=== bilan : $pass PASS, $fail FAIL"
[ "$fail" -eq 0 ]
