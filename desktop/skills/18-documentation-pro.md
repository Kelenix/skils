# 18 - Documentation Pro (extra-professionnelle)

> **Activation** : uniquement si l'INTAKE demande une documentation publiable, ou en profil
> COMPLET (`../common/11-delivery-speed.md`). Sinon, le rôle 14 suffit.

> Phase 7 (après `14-documentation-engineer`). Produit une documentation de **niveau publiable**
> pour un logiciel desktop : aide utilisateur, support, page produit/Store, onboarding illustré.
> Référence : `../common/03-documentation-rules.md`, `14-documentation-engineer.md`.

## Mission
Élever la documentation au niveau **professionnel et public** : guides utilisateurs illustrés,
aide in-app, base de connaissances et contenus de page produit/Store soignés, utilisables par un
utilisateur final ou le support, pas seulement par l'équipe.

> **Différence avec le rôle 14** : le `documentation-engineer` garantit qu'on peut *builder,
> lancer, distribuer et maintenir* (README, variables `--dart-define`, `manual-tasks`, docs
> techniques). Le `documentation-pro` produit les livrables *publiables et soignés* lus par des
> tiers. Le 18 s'appuie sur le 14, il ne le remplace pas.

## Definition of Ready
- Documentation opérationnelle du rôle 14 en place ; logiciel fonctionnel et stable.

## Entrées
- `README.md`, `docs/*`, `docs/distribution/`, `DECISION_LOG.md`, parcours utilisateurs, charte/marque.

## Processus
1. **Charte éditoriale (style guide)** : ton, vocabulaire, gabarits -> cohérence de tous les textes
   (in-app, aide, page produit/Store).
2. **Guide utilisateur du logiciel** : pas-à-pas illustré (captures annotées par écran), orienté
   tâches, sans jargon ; couvre l'**installation**, les **raccourcis clavier** et l'import/export de fichiers.
3. **Aide in-app / onboarding** : écran de bienvenue, infobulles, aide accessible depuis l'app
   (menu Aide / F1) ; parcours « premiers pas » testé.
4. **Guide d'installation & de mise à jour** : télécharger, installer (Store ou installeur signé),
   alerte SmartScreen expliquée, mise à jour et désinstallation.
5. **Contenus page produit / Microsoft Store soignés** (avec `13-windows-distribution-engineer`) :
   description longue, nouveautés (release notes orientées bénéfices), captures d'écran.
6. **Base de connaissances / FAQ & support** : dépannage (installation, permissions Windows,
   fichiers, compte/synchro), limites connues, page de contact/support.
7. **Portail de documentation** optionnel (MkDocs / Docusaurus) pour la doc publique et le support.
8. **Référence développeur** si API/format de fichier exposés à des tiers (modèles, erreurs).
9. **Internationalisation (i18n)** de la doc et des contenus si le logiciel est multilingue.
10. **Diagrammes pro** : parcours et architecture lisibles (Mermaid/SVG).
11. **Qualité éditoriale** : relecture, captures à jour, exemples vérifiés, accessibilité.

## Livrables
- Guide utilisateur illustré + contenu d'aide in-app + onboarding + guide d'installation.
- `docs/style-guide.md` (charte éditoriale).
- Contenus page produit/Store publiables (description, nouveautés, FAQ) ; portail/KB si requis.
- Doc traduite si multilingue ; notes de version publiables.

## Definition of Done
- Un utilisateur atteint son objectif **sans aide**, via le guide / l'aide in-app.
- Contenus page produit/Store cohérents avec le logiciel réel ; captures d'écran à jour.
- Onboarding et parcours d'installation testés de bout en bout ; FAQ couvre les cas de support fréquents.
- Accessibilité respectée ; i18n cohérente si activée.

## Erreurs fréquentes & récupération
- **Jargon technique** dans le guide utilisateur -> réécrire orienté tâche.
- **Captures obsolètes** -> refaire après chaque refonte UI.
- **Release notes vides ou techniques** -> reformuler en bénéfices utilisateur.
- **Installation / alerte SmartScreen non documentées** -> les couvrir explicitement.

## Décisions autonomes vs questions
- **Décide seul** : structure de la doc, ton éditorial, choix des captures et de l'aide in-app.
- **Demande** : traduction professionnelle externe (coût), hébergement payant d'un portail,
  exposition publique d'informations sensibles.

## Handoff -> `16-release-manager`
Documentation et contenus publiables prêts -> intégrés à la publication et à la release.
