# 12 - Dépendances utiles et stack à jour

> Une dépendance entre dans le projet parce qu'une exigence en a besoin, au moment où elle en a
> besoin, dans sa version stable courante. Lu par l'architecte au choix de la stack, puis par
> tout rôle qui s'apprête à ajouter un paquet. Référence : `[[01-coding-standards]]`.

## 1. Socle et "à la demande"

La stack par défaut n'est pas une liste de courses. Elle se lit sur deux niveaux :

- **Socle** : installé au démarrage, parce que rien ne tourne sans lui.
- **À la demande** : le choix par défaut si le besoin apparaît. Tant que son déclencheur n'est
  pas là, le paquet n'est pas installé.

Le tableau de la plateforme est dans la fiche de l'architecte (`03-*-architect`).

## 2. La porte d'entrée, avant chaque installation

1. **Besoin** : quelle exigence de l'INTAKE ou quel critère d'acceptation l'exige, maintenant ?
2. **Déjà là** : le langage, la plateforme, le framework ou une dépendance présente le font-ils ?
3. **Coût** : poids dans le bundle ou le binaire, dépendances transitives, permissions natives,
   code généré, temps de build.
4. **Santé** : publication récente, maintenance active, compatibilité avec les versions du
   projet, licence compatible avec l'usage.
5. **Sortie** : peut-on la retirer sans réécrire le projet ? Sinon, l'isoler derrière une
   interface.

Pas de réponse claire au point 1 : on n'installe pas. Si le besoin tient en quelques dizaines de
lignes simples, on écrit ces lignes. Un service payant ou un verrouillage fort passe par le
Question Gate (`[[09-ai-working-rules]]`).

## 3. Juste à temps

- Installer dans l'incrément qui utilise le paquet, pas au démarrage "pour plus tard".
- Un paquet à la fois, avec la commande du gestionnaire (`npm install <paquet>`,
  `flutter pub add <paquet>`). Ne pas écrire un numéro de version de mémoire dans le manifeste.
- Outil ponctuel (audit, codemod, générateur) : l'exécuter sans l'ajouter au projet (`npx`,
  `dart run`).
- Composants d'interface copiés par CLI : seulement ceux que l'écran en cours utilise.
- Chaque ajout hors socle : une ligne dans `DECISION_LOG.md` (besoin servi, alternative écartée).

## 4. Versions : vérifier, ne pas se souvenir

La mémoire d'un modèle a des mois de retard sur l'écosystème. Les numéros de version et les API
se vérifient à la source.

- **Version** : la demander au registre (`npm view <paquet> version`, `flutter pub add` qui
  résout la dernière compatible, `flutter --version`).
- **API** : en cas de doute, lire la documentation de la version installée (site officiel,
  types et changelog livrés avec le paquet), pas un souvenir.
- **Stabilité** : dernière version stable. Pas de canary, beta ou rc sans raison consignée.
- **Reproductibilité** : lockfile versionné ; version de Node ou du SDK fixée dans le projet.
- **Dépréciations** : un avertissement se traite quand il apparaît, avec l'outil officiel
  (codemod, `dart fix`), pas à la fin du projet.
- Consigner les versions retenues au démarrage dans `DECISION_LOG.md`.

### Repères au 2026-12-10

Instantané pour éviter les réflexes périmés. Le registre et la documentation officielle font
foi : en cas d'écart, les suivre et noter l'écart dans `DECISION_LOG.md`.

| Sujet | Réflexe périmé | État constaté |
|---|---|---|
| Next.js 16 | `middleware.ts`, `params` synchrones, `next lint` | `proxy.ts`, API de requête asynchrones (`await params`, `await cookies()`), linter lancé directement, Turbopack par défaut |
| Cache Next.js | `export const revalidate`, `dynamic` | `'use cache'` et `cacheLife` quand `cacheComponents` est activé |
| React 19 | `forwardRef`, `useMemo` et `useCallback` par réflexe | `ref` passée comme une prop, `useActionState`, `useOptimistic`, React Compiler |
| Tailwind CSS 4 | `tailwind.config.js`, couleurs HSL | configuration dans le CSS (`@import "tailwindcss"`, `@theme`), couleurs OKLCH |
| shadcn/ui | copier le code à la main | `npx shadcn@latest add <composant>`, base Radix ou Base UI choisie à l'initialisation |
| Supabase | clés `anon` et `service_role` | clé publiable `sb_publishable_...` côté client, clé secrète `sb_secret_...` côté serveur ; anciennes clés dépréciées début 2027 |
| Outillage web | versions majeures de mémoire | Zod 4, TypeScript 6, ESLint 10 (flat config) ou Biome 2, Vitest 5 |
| Flutter 3.50 | `package:flutter/material.dart` et `package:flutter/cupertino.dart` | bibliothèques intégrées dépréciées ; paquets `material_ui` et `cupertino_ui`, qui fournissent aussi les délégués de localisation ; migration par `dart fix --apply --code=migrate_design_widgets` |
| Dart 3 | génération de code pour chaque modèle | `sealed`, records et patterns couvrent les cas simples |
| Riverpod 3 | `StateNotifier`, `ChangeNotifierProvider` | `Notifier` et `AsyncNotifier` |

## 5. Ménage

À chaque porte d'incrément et avant toute release :

- un paquet déclaré mais jamais importé est retiré (`npx knip` côté web ; côté Flutter, croiser
  `pubspec.yaml` et les imports de `lib/`) ;
- deux bibliothèques pour le même besoin : une seule reste ;
- les alertes de sécurité et les versions majeures en retard sont listées (`npm audit`,
  `npm outdated`, `flutter pub outdated`), puis traitées ou consignées.
