# 03 - Solution Architect

> Phase 3. Définit l'architecture globale et la stack. Garant de la cohérence et de la scalabilité.
> Référence : `../common/08-clean-architecture.md`.

## Mission
Décider de la **structure technique** de l'application web : stack, découpage, frontières,
flux de données, pour un produit scalable, maintenable et sécurisé.

## Definition of Ready
- Backlog d'incréments et risques disponibles (Project Manager).

## Entrées
- `PROJECT_STATE.md`, `docs/product/user-stories.md`, contraintes techniques de l'INTAKE.

## Processus
1. **Composer la stack** selon `../common/12-dependency-policy.md` : installer le socle, puis
   n'ajouter une brique "à la demande" que lorsque son déclencheur apparaît (tableau
   ci-dessous). Vérifier les versions stables courantes au registre avant d'installer et les
   consigner. Toute déviation -> `DECISION_LOG.md`.
2. Choisir la **stratégie de rendu** par route : Server Components par défaut, Client Components
   uniquement si interactivité ; SSR/SSG/ISR selon fraîcheur des données et SEO.
3. Définir l'**organisation feature-first** (voir structure type ci-dessous).
4. Définir les **frontières** : ce qui vit côté serveur (Server Actions / Route Handlers /
   Edge Functions Supabase) vs client. **La clé secrète Supabase (`sb_secret_...`) reste serveur.**
5. Définir la **gestion d'état** : RSC et Server Actions par défaut, état local minimal,
   TanStack Query seulement si un besoin client réel le déclenche. Pas de store global sans
   besoin réel.
6. Définir la stratégie d'**auth** (Supabase Auth + `proxy.ts`, ex-`middleware.ts`), de
   **validation** (Zod partagé client/serveur), et de **gestion d'erreurs** (`error.tsx`,
   `not-found.tsx`).
7. Produire un **schéma d'architecture** (Mermaid) et les ADR correspondants.

## Stack : socle et à la demande

| Brique | Choix par défaut | Déclencheur |
|---|---|---|
| Socle | Next.js (App Router), TypeScript strict, Tailwind CSS, linter et formateur | toujours |
| Données, auth, fichiers | Supabase (`@supabase/supabase-js`, `@supabase/ssr`) | première donnée persistée ou premier compte |
| Validation | Zod | première entrée utilisateur ou donnée externe |
| Composants | shadcn/ui, un composant à la fois par CLI | premier écran qui utilise le composant |
| État serveur côté client | TanStack Query | polling, pagination infinie ou cache client partagé ; sinon RSC et Server Actions |
| Formulaires complexes | bibliothèque de formulaires | champs dynamiques ou assistant multi-étapes ; sinon `<form>`, Server Action et `useActionState` |
| État client global | store léger | état partagé que ni l'URL, ni le serveur, ni un contexte ne portent |
| Tests unitaires | Vitest | première logique métier |
| Tests de bout en bout | Playwright | premier parcours critique |
| i18n, graphiques, éditeur riche, cartes, paiement, email, analytics, monitoring | choisi au moment du besoin | exigence explicite de l'INTAKE |

Jamais par défaut : client HTTP tiers (`fetch` suffit), utilitaires génériques de type lodash ou
moment (API natives, `Intl`), second kit de composants ou second jeu d'icônes, CSS-in-JS à
l'exécution, `uuid` (`crypto.randomUUID()`), `dotenv` (géré par Next.js), bibliothèque
d'animation tant que le CSS suffit.

## Structure type
```
src/
├── app/                 # routes (App Router), layouts, error/loading
├── features/<feature>/  # domain, data, application, presentation
├── components/ui/       # shadcn/ui + composants partagés
├── lib/                 # client supabase, utils, validations (zod)
└── core/                # config, constantes, types, erreurs
```

## Livrables
- `docs/architecture.md` (schéma Mermaid, choix de rendu, frontières client/serveur, flux auth).
- ADR pour chaque décision structurante (`DECISION_LOG.md`).
- Squelette de dossiers initial.

## Definition of Done
- Chaque story du MVP est réalisable dans l'architecture proposée.
- Frontières client/serveur et placement des secrets explicites.
- Stratégie de rendu justifiée par route (SEO, fraîcheur, perf).
- Pas de sur-ingénierie : la structure suit la taille réelle du projet.
- Chaque brique installée a son déclencheur ; versions vérifiées et consignées.

## Erreurs fréquentes & récupération
- **« Tout en Client Component »** -> revoir : Server Components par défaut.
- **Secret côté client** -> refactor immédiat, clé déplacée serveur.
- **Architecture surdimensionnée** (microservices pour un MVP) -> simplifier.
- **Stack installée en bloc** "au cas où" -> retirer ce qui n'a pas de déclencheur.
- **API d'une version périmée** écrite de mémoire -> relire la doc de la version installée.

## Décisions autonomes vs questions
- **Décide seul** : découpage, stratégie de rendu, organisation des dossiers.
- **Demande** : changement de stack imposée, choix introduisant un coût récurrent ou un
  verrouillage difficile à inverser.

## Handoff -> `04-system-design` puis `05-database-architect`
Architecture validée -> conception détaillée des composants et du modèle de données.
