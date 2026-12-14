# 17 - Barre latérale des espaces Admin et Utilisateur

> Tout projet web ou desktop qui a une interface Admin ou Utilisateur la construit autour d'une
> barre latérale de navigation. C'est systématique, pas un choix de design au cas par cas.
> Lu par `06-ui-ux-designer` à la conception, par `07-frontend-engineer` (web) ou
> `07-flutter-engineer` (desktop) à l'implémentation, puis par la QA et la revue.
> Référence : `[[04-security-fundamentals]]`, `[[13-anti-ai-slop]]`, `[[16-work-breakdown]]`.

## 1. Portée

- **Concerné** : chaque espace qu'un rôle retrouve une fois connecté pour gérer ses données, sur
  le web comme sur desktop : administration (back-office), espace utilisateur, client, membre,
  vendeur... Le tableau de bord de l'espace (sa page d'accueil) et toutes ses autres pages
  s'affichent dans la même mise en page, barre comprise.
- **Plusieurs rôles** : une barre par espace (`/admin`, `/compte`...), ou une seule barre dont les
  entrées suivent le rôle connecté.
- **Pas concerné** : les pages publiques (accueil du site, tarifs, connexion, inscription), qui
  gardent leur en-tête, et les applications mobiles, qui suivent la navigation de leur plateforme.

## 2. Contenu

De haut en bas :

1. **En-tête** : nom ou logo du produit, qui ramène au tableau de bord de l'espace.
2. **Navigation** : une entrée par section, avec une icône et un libellé court. Au-delà de
   7 entrées, elles se regroupent par thème sous un titre de groupe.
3. **Pied** : le compte connecté (nom, rôle), ses paramètres et la déconnexion.

L'entrée de la page courante est mise en évidence. Une entrée n'apparaît que si le rôle connecté
y a droit.

## 3. Comportement

- **Dépliée** : environ 16rem (256 px), libellés visibles.
- **Repliable** : l'utilisateur la réduit à une colonne d'icônes, le libellé passant en
  info-bulle ; son choix est mémorisé d'une visite à l'autre.
- **Fixe** : la barre reste en place quand le contenu défile ; sa liste défile seule si elle
  dépasse la hauteur.
- **Petit écran** : sous 768 px de large (téléphone, fenêtre étroite), la barre devient un tiroir
  ouvert par un bouton menu, refermé par Échap, par un clic à côté ou au choix d'une entrée.
- **Côté** : à gauche ; à droite pour une langue qui s'écrit de droite à gauche.
- **Apparence** : couleurs, police et densité viennent de la direction visuelle du projet, jamais
  du thème d'origine du composant (`[[13-anti-ai-slop]]`).

## 4. Mise en place

**Web (Next.js, shadcn/ui)**

- La barre vit dans le `layout.tsx` de l'espace (par exemple `app/admin/layout.tsx`) : elle reste
  montée d'une page à l'autre, et aucune page de l'espace ne se construit hors de ce layout.
- Composant `Sidebar` de shadcn/ui, ajouté par la CLI (`npx shadcn@latest add sidebar`) au
  premier écran de l'espace, avec `collapsible="icon"`. L'entrée courante passe par `isActive`,
  le bouton menu par `SidebarTrigger`.
- Le choix replié ou déplié est gardé dans un cookie, lu par le layout et passé à `defaultOpen`
  du `SidebarProvider` : la page s'affiche directement dans le bon état.

**Desktop (Flutter, go_router)**

- Une `ShellRoute` entoure les routes de l'espace et place la barre à gauche du contenu.
  `StatefulShellRoute` si chaque section doit garder son état quand on passe à une autre.
- La barre est un `NavigationRail` (`extended` pour afficher les libellés) ou un panneau tiré du
  thème ; un `LayoutBuilder` choisit entre barre dépliée, icônes et tiroir selon la largeur.

Sur les deux plateformes, la barre arrive avec le premier incrément qui ouvre un espace connecté,
même avec une seule entrée ; les incréments suivants y ajoutent les leurs
(`[[16-work-breakdown]]`).

## 5. Accessibilité

- **Web** : la barre est un `<nav>` avec un `aria-label` ; le lien de la page courante porte
  `aria-current="page"` ; le bouton qui replie ou ouvre la barre annonce son état
  (`aria-expanded`).
- **Desktop** : chaque entrée garde un libellé `Semantics`, même repliée ; le focus parcourt la
  barre, puis le contenu.
- **Partout** : tout se fait au clavier, le focus reste visible, les contrastes atteignent AA.

## 6. Sécurité

Masquer une entrée ne protège rien. Chaque page et chaque action de l'espace vérifie le droit du
rôle : côté serveur sur le web ; dans les repositories sur desktop, et par RLS côté serveur si les
données sont dans le cloud (`[[04-security-fundamentals]]`). Une page hors du rôle, ouverte
directement par son adresse ou sa route, est refusée.

## 7. Contrôle

- [ ] Chaque espace connecté a sa barre ; toutes ses pages, tableau de bord compris, s'y affichent.
- [ ] Entrées conformes au rôle, page courante mise en évidence, compte et déconnexion en bas.
- [ ] Repliable en icônes avec choix mémorisé ; tiroir sous 768 px de large.
- [ ] Clavier, focus visible et libellés accessibles vérifiés (`aria-current` sur le web).
- [ ] Une page hors du rôle, ouverte directement, est refusée.
