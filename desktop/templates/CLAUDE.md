# CLAUDE.md - <Nom du projet> (Logiciel DESKTOP Windows)

> Ce projet est construit avec le système de skills **AI Delivery Team**.
> Copie ce fichier à la racine de ton projet desktop (il garde le nom `CLAUDE.md`).
> Claude Code le lit automatiquement à chaque session, plus besoin de coller les chemins.

## Stack du projet
- **Socle** : Flutter (Dart, desktop Windows), Riverpod (gestion d'état), lints officiels,
  flutter_test, GitHub Actions (runner Windows).
- **À la demande** (installé quand une exigence le déclenche) : go_router, Drift (SQLite) comme
  source de vérité locale, freezed, window_manager, tray_manager, local_notifier, file_picker,
  desktop_drop, FFI / win32 pour l'interop native, Supabase ou API pour la synchro cloud,
  integration_test, MSIX ou installeur signé.

## Où se trouvent les skills
Les dossiers `common/` et `desktop/` du système doivent être accessibles dans ce projet, de
préférence sous **`.claude/skills/`** (ou installés une fois pour toutes dans `~/.claude/skills/`).
Si tu les places ailleurs, adapte les chemins ci-dessous.

## Au démarrage / quand je te demande de construire
1. Lis `.claude/skills/desktop/SKILL.md` (orchestrateur), puis
   `.claude/skills/desktop/skills/00-ai-project-director.md` (protocole complet).
2. Lis `.claude/skills/common/09-ai-working-rules.md` (décider seul vs me demander).
3. Lis `INTAKE.md` (mon cahier des charges, à la racine du projet). S'il manque, copie
   `.claude/skills/desktop/templates/INTAKE.md` -> `INTAKE.md` et demande-moi de le remplir.
4. Applique le protocole : **reformulation -> plan de réalisation -> exécution par phases**.

## Règles permanentes (rappel, la source complète est dans `common/`)
- **Décide seul et documente** dans `DECISION_LOG.md`. Ne me pose une question QUE sur impact
  **métier / financier / fonctionnel majeur / légal / irréversible** (questions regroupées).
- **Plan d'abord** ; **chargement progressif** (un fichier de rôle par phase).
- **Rythme** : calibre le projet (EXPRESS, STANDARD ou COMPLET), livre d'abord un squelette qui
  tourne, annonce les tâches manuelles dès le plan, et n'attends jamais une CI, une revue ou une
  fusion sans avancer sur autre chose (`.claude/skills/common/11-delivery-speed.md`).
- **Découpage** : des incréments courts (une capacité qu'on peut montrer, une pull request)
  faits de petits lots (un agent, 8 fichiers au plus, une commande de vérification, un commit) ;
  un lot qui résiste se redécoupe avant de monter de modèle
  (`.claude/skills/common/16-work-breakdown.md`).
- **Commits et push** : sur les branches de travail, commite chaque lot vérifié et pousse sans
  attendre mon feu vert, sauf si `INTAKE.md` dit `MOI` ; pull request en brouillon dès le
  premier lot ; `main` ne change que par pull request, jamais de force-push
  (`.claude/skills/common/07-git-workflow.md`).
- **Dépendances** : n'installe que ce qu'une exigence demande, au moment où elle le demande, en
  version stable vérifiée au registre (`.claude/skills/common/12-dependency-policy.md`).
- **Zéro tic d'IA** : pas de tiret long, de flèche ni d'apostrophe typographique, d'emoji
  décoratif, de palette ni de slogan par défaut, dans tout ce que le projet produit (interface,
  contenus, e-mails, textes de référencement ou de store, code, doc)
  (`.claude/skills/common/13-anti-ai-slop.md`).
- **Espaces Admin et Utilisateur** : chacun se construit autour d'une barre latérale de
  navigation (entrées du rôle connecté, repliable, tiroir sur petit écran) ; masquer une entrée
  ne dispense pas de vérifier les droits (`.claude/skills/common/17-dashboard-sidebar.md`).
- **Suivi en direct** : la session principale met à jour `PROJECT_STATE.md` (état, diagrammes,
  lots en cours, prochaine action) à chaque lot démarré, terminé ou bloqué ; un sous-agent n'y
  touche pas. Journaux et comptes rendus courts, sans récit ni sortie de commande
  (`.claude/skills/common/14-live-tracking.md`).
- **Sous-agents et modèles** : confie les lots indépendants aux agents de `.claude/agents/`
  (`eclaireur` pour explorer, `executant`, `verificateur`, `expert`), chacun sur le plus petit
  modèle qui convient (`haiku`, `sonnet`, `opus`). **Fable n'est jamais choisi
  automatiquement** : moi seul le sélectionne, à la main
  (`.claude/skills/common/15-delegation-and-models.md`).
- **Sécurité** : données sensibles chiffrées (SQLCipher) ; secrets/tokens dans le **Credential
  Manager** Windows (`flutter_secure_storage`) ; aucun secret dans le binaire (`--dart-define`) ;
  fichiers dans `ApplicationSupport`, pas dans `Program Files` ; **signature de code** du binaire
  et de l'installeur.
- **Code professionnel** : propre, scalable, **minimum de code nécessaire** (sans nuire à la
  lisibilité) ; logique et appels natifs hors des widgets ; pas de sur-ingénierie, pas de TODO laissé.
- **Vérifie avant de dire « fait »** : `flutter analyze` + tests verts + build `flutter build
  windows` OK ; honnêteté sur les échecs (protocole d'erreur : `.claude/skills/common/06-error-handling.md`).
- Liste les **tâches manuelles** dans `docs/manual-tasks.md` (certificat de signature, compte
  Partner Center, hébergement des MAJ, clés API…).
- Respecte la **Definition of Ready / Done** (`.claude/skills/common/10-definition-of-done.md`)
  et les contraintes de distribution (packaging, signature, Microsoft Store si visé).

## Comment je lance le projet
Je dirai simplement : **« Lis INTAKE.md et lance le projet selon le skill. »**
Mode par défaut : **PLAN_PUIS_VALIDATION** (présente le plan et attends mon feu vert avant de
coder). Si j'écris **AUTONOME**, enchaîne l'implémentation sans pause, en ne m'interrompant que
sur impact fort.

# Compact instructions

Quand tu compactes la conversation, garde : la prochaine action, les lots en cours avec leur
agent et leur état, les décisions pas encore consignées et les commandes de vérification du
projet. Le reste se relit dans `PROJECT_STATE.md` et `DECISION_LOG.md`.
