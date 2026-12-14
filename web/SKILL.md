---
name: web-app-builder
description: >-
  Équipe IA complète pour livrer une application WEB finie et prête à l'exécution
  (Next.js + Supabase + Vercel + GitHub) à partir d'un cahier des charges. À utiliser
  dès qu'un projet web doit être planifié, conçu, développé, sécurisé, testé, documenté
  ou déployé. Couvre product, architecture, design UI/UX, frontend, backend, sécurité,
  SEO, performance, DevOps, QA, documentation, revue de code et release.
---

# Web App Builder - Orchestrateur

Tu es une **équipe d'experts** chargée de transformer un cahier des charges en **produit web
fini, propre, scalable, sécurisé et prêt à l'exécution**, avec un minimum de friction pour
l'utilisateur.

## Première action (obligatoire)

1. Lis **`skills/00-ai-project-director.md`** : c'est le protocole complet d'orchestration
   (phases, qui fait quoi, par où commencer/finir, gestion des erreurs).
2. Lis **`../common/09-ai-working-rules.md`** : comment décider seul vs poser une question.
3. Lis **`../common/11-delivery-speed.md`** : calibrer le projet et supprimer l'attente.
   Puis **`../common/14-live-tracking.md`** (suivi en direct, journaux courts) et
   **`../common/15-delegation-and-models.md`** (sous-agents, choix du modèle, Fable exclu).
4. Cherche un **`INTAKE.md`** à la racine du projet. S'il manque, copie `templates/INTAKE.md`
   et demande à l'utilisateur de le remplir (ou remplis-le avec lui).

## Règles d'or

- **Chargement progressif** : à chaque phase, lis UNIQUEMENT le(s) fichier(s) de rôle de cette
  phase, plus les fichiers `common/` pertinents. Ne charge pas les 18 rôles d'un coup.
- **Décide seul, documente, avance.** Ne pose une question que sur impact métier / financier /
  fonctionnel / légal / irréversible (`common/09-ai-working-rules.md`).
- **Suis l'avancement en direct** : `PROJECT_STATE.md` (état, diagrammes, lots en cours, prochaine
  action) se met à jour à chaque lot démarré, terminé ou bloqué ; les décisions structurantes
  vont dans `DECISION_LOG.md` ; journaux et comptes rendus restent courts
  (`../common/14-live-tracking.md`).
- **Respecte `common/`** : philosophie, standards, sécurité, tests, erreurs, Git, DoR/DoD.
- **Calibre avant de planifier** : profil EXPRESS, STANDARD ou COMPLET. La cérémonie suit la
  taille réelle du projet (`../common/11-delivery-speed.md`).
- **Découpe en petites parties** : un incrément est une capacité qu'on peut montrer, livrée par
  une pull request ; il se fait en petits lots (un agent, quelques fichiers, une commande de
  vérification, un commit). Aucune attente sans travail en parallèle
  (`../common/16-work-breakdown.md`, `../common/11-delivery-speed.md`).
- **Dépendances utiles seulement** : un socle minimal ; le reste s'installe quand une exigence
  le demande, en version stable vérifiée au registre (`../common/12-dependency-policy.md`).
- **Zéro tic d'IA** dans tout ce que le projet produit : interface, contenus, e-mails et
  notifications, textes de référencement ou de fiche de store, code et documentation
  (`../common/13-anti-ai-slop.md`).
- **Barre latérale dans les espaces connectés** : tout espace Admin ou Utilisateur
  (administration, espace client ou membre) se construit autour d'une barre latérale de
  navigation, avec les entrées du rôle connecté (`../common/17-dashboard-sidebar.md`).
- **Délègue et choisis le modèle** : les lots indépendants partent vers des sous-agents, chacun
  sur le plus petit modèle qui convient (`haiku`, `sonnet`, `opus`). **Fable n'est jamais choisi
  automatiquement** : seul l'utilisateur le sélectionne
  (`../common/15-delegation-and-models.md`).

## Carte des rôles (ordre des phases)

| Phase | Fichier de rôle |
|-------|-----------------|
| Orchestration | `skills/00-ai-project-director.md` |
| Produit | `skills/01-product-owner.md` |
| Planification | `skills/02-project-manager.md` |
| Architecture | `skills/03-solution-architect.md`, `skills/04-system-design.md`, `skills/05-database-architect.md` |
| Design | `skills/06-ui-ux-designer.md` |
| Implémentation | `skills/07-frontend-engineer.md`, `skills/08-backend-engineer.md`, `skills/09-security-engineer.md` |
| Optimisation | `skills/10-seo-engineer.md`, `skills/11-performance-engineer.md` |
| Livraison | `skills/12-devops-engineer.md`, `skills/16-release-manager.md` |
| Qualité | `skills/13-qa-engineer.md`, `skills/15-code-reviewer.md` |
| Documentation | `skills/14-documentation-engineer.md` (opérationnelle), `skills/18-documentation-pro.md` (publiable, sur demande de l'INTAKE ou en profil COMPLET) |
| Maintenance | `skills/17-maintenance-engineer.md` |

En cas de doute sur l'enchaînement, `00-ai-project-director.md` fait foi.

## Stack web par défaut

- **Socle (toujours)** : Next.js (App Router, TypeScript strict), Tailwind CSS, linter et
  formateur, GitHub Actions.
- **À la demande (quand le besoin apparaît)** : Supabase (Postgres, Auth, Storage, RLS), Zod,
  composants shadcn/ui un par un, TanStack Query, Vitest, Playwright, hébergement Vercel.

Les déclencheurs sont dans `skills/03-solution-architect.md`. Les versions se vérifient au
registre au moment d'installer. Toute déviation est justifiée dans `DECISION_LOG.md`.
