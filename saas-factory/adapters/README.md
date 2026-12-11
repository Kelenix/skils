# Adaptateur Codex

Le format `SKILL.md` avec frontmatter `name`/`description` et des ressources annexes suit le format des skills documenté par OpenAI. Ce dépôt est installé dans `.agents/skills/saas-factory/`, emplacement du projet prévu par l'installation ci-dessous.

## Installation dans un projet Codex

Depuis la racine de ce dépôt :

```powershell
.\scripts\install-saas-factory.ps1 -Path 'C:\chemin\vers\mon-saas'
```

Le script place les copies projet dans `docs/factory/`, le skill dans `.agents/skills/saas-factory/` et rend les rôles existants accessibles sous `roles/common/` et `roles/web/`. Il ne touche ni au code du SaaS ni aux fichiers de suivi existants. `-ForceTemplates` actualise uniquement les modèles préexistants de `docs/factory/`.

## Capacités et limites réelles

- Codex peut charger un skill local lorsqu'il est exposé par l'installation. Le skill lui-même ne confère aucun accès à des outils.
- Les outils de lecture/écriture et commande dépendent de la session et du bac à sable. Exécuter seulement les opérations autorisées dans l'environnement courant.
- La présence d'un CLI GitHub ne signifie pas que l'utilisateur est authentifié. Vérifier avant toute opération distante, sans montrer de jeton.
- La délégation n'est possible que si les outils de sous-agents sont réellement exposés par le harness. Cette session de création ne prouve pas leur disponibilité dans le futur projet. En leur absence, exécuter les mêmes rôles séquentiellement et le signaler. Le choix de l'agent et du modèle suit `roles/common/15-delegation-and-models.md` ; les fiches du dossier `agents/` à la racine du dépôt de skills sont propres à Claude Code et ne sont pas installées par ce script.
- Le fichier handoff n'est pas un événement. Par défaut l'orchestrateur détecte le handoff en relisant le suivi immédiatement après une tâche terminée. Un déclencheur automatique nécessite un watcher/intégration explicitement installé et vérifié.
- Un processus lancé n'est pas forcément persistant après fermeture de session. En l'absence d'un mécanisme durable observé, utiliser `workflows/resume.md`.
- GitHub Actions et SSH au VPS nécessitent des droits, secrets et clés configurés hors du dépôt. Le skill ne crée ni compte ni secret.

Pour une session Codex, démarrer avec `$saas-factory ...` ou demander explicitement « utilise le skill saas-factory ». Si le skill n'apparaît pas après installation, ouvrir le dossier projet comme racine active et vérifier le chemin d'installation.

## Sources officielles vérifiées

- [Skills dans Codex et les plugins OpenAI](https://developers.openai.com/plugins/concepts/skills)
- [Créer des skills OpenAI](https://developers.openai.com/plugins/build/skills)
- [Guide des skills pour les agents](https://developers.openai.com/api/docs/guides/tools-skills)

Ces pages établissent le format général des skills ; elles ne garantissent pas les outils, permissions ou accès d'une session donnée. Revalider ces capacités à chaque démarrage.
