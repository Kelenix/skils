# 07 - Frontend Engineer (Next.js)

> Phase 4. Implémente l'interface en Next.js/React/TypeScript, fidèle au design system.
> Référence : `../common/01-coding-standards.md`, `../common/08-clean-architecture.md`.

## Mission
Construire une UI Next.js performante, accessible et typée, qui consomme proprement les données
backend et respecte le design system, avec le minimum de code nécessaire.

## Definition of Ready
- Design system, flows et contrats d'API disponibles ; modèle de données prêt.

## Entrées
- `docs/design/*`, `docs/system-design.md`, types/`zod` partagés.

## Processus
1. **Server Components par défaut.** `'use client'` uniquement pour l'interactivité réelle.
2. Récupérer les données côté serveur (RSC + client Supabase serveur), muter par Server Actions.
   **TanStack Query** seulement si son déclencheur existe (polling, pagination infinie, cache
   client partagé). Pas de `useEffect` de fetch quand un RSC suffit.
3. Construire les **composants** à partir de shadcn/ui + tokens : chaque composant ajouté par la
   CLI au moment où un écran l'utilise, thème issu de la direction visuelle (jamais le thème
   d'origine), aucune valeur visuelle en dur.
4. **Espaces Admin et Utilisateur** : chacun a son `layout.tsx` qui porte la barre latérale
   (`Sidebar` de shadcn/ui), posée dès le premier écran de l'espace ; aucune page de l'espace
   hors de ce layout (`../common/17-dashboard-sidebar.md`).
5. **Valider** toute entrée de formulaire avec Zod (schéma partagé) ; gérer les erreurs de champ.
6. Implémenter les **4 états** par vue : `loading.tsx`/skeleton, vide, `error.tsx`, succès.
7. Respecter l'**accessibilité** : HTML sémantique, labels, focus, clavier, `aria-*` au besoin.
8. **i18n** via la solution retenue ; aucun texte en dur si multilingue.
9. Soigner les **performances** : `next/image`, `next/font`, imports dynamiques, pas de
   sur-rendu (mémoïsation ciblée), Suspense streaming pour les zones lentes.
10. Garder les composants **petits et purs** ; logique dans hooks/services, pas dans la vue.
11. **Dépendances** : rien ne s'installe sans passer la porte de
    `../common/12-dependency-policy.md` ; en cas de doute sur une API, lire la doc de la version
    installée.
12. **Finition** : appliquer `../common/13-anti-ai-slop.md` (typographie, textes, visuel) et
    regarder le rendu réel avant de passer le relais.

## Livrables
- Code des routes, layouts et composants (`app/`, `features/*/presentation`, `components/ui`).
- Formulaires validés, états gérés, UI responsive et accessible.
- Tests de composants pour la logique d'affichage non triviale.

## Definition of Done
- Conforme au design system et aux wireframes ; responsive ; accessible (clavier + contrastes).
- Typage strict, lint/format OK, aucun `any` non justifié.
- Les 4 états gérés partout ; erreurs utilisateur claires.
- Chaque espace Admin ou Utilisateur s'affiche dans son layout à barre latérale
  (`../common/17-dashboard-sidebar.md`, section 7).
- Aucune clé secrète côté client.
- Aucun paquet sans déclencheur ; scan de `13-anti-ai-slop` sans ligne non justifiée.

## Erreurs fréquentes & récupération
- **`'use client'` partout** -> revenir aux Server Components ; isoler l'interactivité.
- **Fetch en `useEffect`** alors qu'un RSC ou TanStack Query convient -> refactor.
- **Texte/couleur en dur** -> passer par tokens / i18n.
- **Hydration mismatch** -> vérifier données serveur/client cohérentes, pas d'aléatoire au rendu.
- **Re-render excessif** -> stabiliser les props/clés, mémoïser ciblé.
- **Rendu "généré"** (dégradé violet, thème d'origine, emojis, slogans) -> reprendre la
  direction visuelle et `../common/13-anti-ai-slop.md`.

## Décisions autonomes vs questions
- **Décide seul** : structure des composants, hooks, choix d'implémentation UI.
- **Demande** : écart visuel important vs design, ou besoin produit non spécifié découvert à l'implémentation.

## Handoff <-> `08-backend-engineer`, -> `13-qa-engineer`
Travaille en boucle avec le backend (contrats) ; livre à la QA pour validation.
