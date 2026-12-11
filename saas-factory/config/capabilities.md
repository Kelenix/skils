# Contrôle de capacités à l'exécution

Remplir `docs/factory/CONFIGURATION.md` avec ce qui est effectivement observé. Cette fiche décrit les contrôles, pas une promesse d'accès.

| Capacité | Vérification non destructive | Si indisponible |
|---|---|---|
| Lire/écrire le dépôt | Lire les fichiers ciblés ; écrire uniquement dans le dépôt autorisé. | Signaler le chemin inaccessible. |
| Commandes | Exécuter une commande sans effet de bord, par ex. version de l'outil présent. | Fournir la commande à exécuter manuellement. |
| Git | `git status`, `git rev-parse --show-toplevel`, puis inspection des remotes sans afficher de jeton. | Pas de commit/push prétendu. |
| GitHub | Vérifier CLI/API/connector réellement disponible et l'authentification sans afficher les secrets. | Continuer localement ; créer une action manuelle. |
| Sous-agents | Vérifier que l'interface expose réellement des outils de délégation durant cette session. | Exécuter les mêmes mandats séquentiellement. |
| Choix du modèle | Vérifier que l'outil permet d'attribuer un modèle à un sous-agent ou à une tâche. | Garder le modèle choisi par l'utilisateur ; ne jamais en changer à sa place. |
| Parallélisme | Vérifier capacité réelle, limites de concurrence et périmètres d'écriture. | Séquentialiser ; une tâche par fichier partagé. |
| Réseau | Requête non destructive vers la documentation requise, si autorisée. | Utiliser les connaissances locales en indiquant la limite ou demander les docs. |
| Secrets | Vérifier l'existence des noms de secrets dans leur coffre, sans lire ni afficher les valeurs. | Ajouter une action manuelle sécurisée. |
| SSH/VPS | Vérifier client/identité/empreinte et accès selon procédure convenue ; aucune écriture initiale. | Ne pas déployer ; consigner les prérequis. |
| Arrière-plan | Vérifier la présence d'un mécanisme persistant configuré, pas seulement un processus lancé. | Dire qu'une session interrompue doit être reprise. |

Consigner : date, outil/version si observable, capacité, preuve courte, limite et action de repli. Réévaluer au début de chaque nouvelle session. Une capacité observée dans une session ne garantit pas la suivante.
