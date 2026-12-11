# SaaS Factory

Workflow réutilisable pour cadrer, construire, vérifier et livrer un SaaS sans lancer de projet fictif.

## Ce qui existe déjà

Le dépôt contient des rôles utiles dans `web/skills/` et des règles transversales dans `common/`. SaaS Factory les orchestre et complète les éléments manquants : validation du périmètre, suivi de tâches vérifiables, transmissions QA, actions manuelles, reprise de session et livraison VPS. Les rôles web restent la source de référence pour leurs domaines ; ce système ne copie pas leur texte dans de nouvelles fiches.

## Installation

Depuis la racine de ce dépôt, dans PowerShell :

```powershell
.\scripts\install-saas-factory.ps1 -Path 'C:\chemin\vers\mon-saas'
```

Le script installe le skill sous `.agents/skills/saas-factory/` et copie les modèles vierges vers `docs/factory/`. Il ne remplace pas les fichiers de suivi existants ; `-Force` ne met à jour que les modèles déjà présents dans `docs/factory/`. Il installe les rôles web et règles communes comme références locales du skill.

## Démarrer / reprendre

Dans Codex, depuis le dépôt de l'application :

```text
$saas-factory Démarre le projet. Analyse le cahier des charges fourni dans <chemin>, prépare docs/factory/, relève les décisions structurantes et attends ma validation du périmètre avant le développement.
```

```text
$saas-factory Reprends le projet depuis docs/factory/STATE.md. Vérifie l'état réel des fichiers, de Git et des processus avant de continuer.
```

Les modèles initiaux sont dans `templates/`. Les données projet vont exclusivement dans `docs/factory/`.

## Contenu

- `SKILL.md` : point d'entrée et portes de phase.
- `config/` : profil projet, capacités et autonomie.
- `agents/` : mandats des rôles, reliés aux skills experts existants.
- `workflows/` : démarrage, conception, construction, QA, configuration manuelle, release, déploiement et reprise.
- `templates/` et `checklists/` : suivi de projet, rapports et portes de qualité.
- `adapters/` : installation Codex et limites vérifiables.

Le suivi de projet est un mécanisme de reprise, pas un déclencheur automatique. La QA commence quand l'orchestrateur détecte un handoff après une tâche ou un incrément ; sans observateur d'événements configuré, elle est déclenchée à la prochaine étape de l'orchestrateur.
