# Cahier des charges (INTAKE) - Logiciel Desktop Windows

> Remplis ce fichier le plus complètement possible. Les champs vides seront comblés par des
> **hypothèses raisonnables** que Claude documentera. Plus c'est précis, moins il y aura de
> questions et d'allers-retours.

## 1. Vision & objectif
- **Nom du logiciel** :
- **En une phrase, le logiciel sert à** :
- **Problème résolu** :
- **Indicateur de succès** :

## 2. Plateformes & environnement
- **Cible** : Windows (par défaut), aussi macOS / Linux ? :
- **Versions Windows minimales** (sinon : Windows 10 64-bit) :
- **Mode connecté requis, ou 100 % hors-ligne / local ?** :
- **Multi-écran / grandes résolutions / mise à l'échelle DPI à prévoir ?** :

## 3. Utilisateurs
- **Cible principale** (grand public / métier / interne) :
- **Rôles / types de comptes** :

## 4. Fonctionnalités
- **Indispensables (MVP)** :
  1.
  2.
- **Souhaitables (plus tard)** :
- **Hors périmètre** :

## 5. Intégration système & natives
- **Icône dans la barre d'état (system tray) ?** :
- **Notifications natives Windows ?** :
- **Démarrage automatique avec Windows ?** :
- **Import / export de fichiers, glisser-déposer ?** :
- **Associations de fichiers / protocole personnalisé (ouvrir un `.xxx` avec l'app) ?** :
- **Impression, presse-papiers, accès registre / API Windows (Win32/FFI) ?** :
- **Mode multi-fenêtres / fenêtre unique (single instance) ?** :

## 6. Contenu & données
- **Principales entités** :
- **Stockage** : base locale SQLite (défaut) / fichiers / cloud :
- **Données sensibles / personnelles (chiffrement au repos requis ?)** :
- **Synchronisation cloud / multi-postes requise ?** :
- **API / services tiers** :

## 7. Design & marque
- **Charte existante ?** (couleurs, logo, police) :
- **Style** : Material 3 / Fluent (Windows) / sur-mesure :
- **Barre de titre** : native Windows / personnalisée :
- **Références / logiciels que tu aimes** :
- **À éviter** (styles, couleurs, formulations que tu ne veux pas voir) :
- **Langues** :

## 8. Contraintes techniques
- **Stack imposée ?** (sinon : Flutter + Riverpod + Drift/SQLite par défaut) :
- **Backend imposé ?** (sinon : local Drift ; Supabase si cloud) :
- **Intégrations obligatoires** :

## 9. Distribution & contraintes métier
- **Canal visé** : téléchargement direct (installeur signé) / Microsoft Store / winget :
- **Certificat de signature de code déjà disponible ?** (Authenticode OV/EV) :
- **Compte Microsoft Partner Center déjà créé ?** (si Store, ~19 $ unique) :
- **Mises à jour automatiques souhaitées ?** :
- **Budget mensuel max (services tiers / cloud)** :
- **Échéance / délai** :
- **Réglementations applicables** (RGPD, etc.) :

## 10. Préférences de décision
- Sur les choix sans impact fort, Claude décide seul : **OUI / NON** (défaut : OUI).
- Sujets sur lesquels tu veux **absolument** être consulté :
- **Profil du projet** : EXPRESS / STANDARD / COMPLET (défaut : choisi par Claude selon la taille).
- **Documentation publiable** (portail, guide illustré) : OUI / NON (défaut : NON).
- **Commits et push sur les branches de travail** : CLAUDE / MOI (défaut : CLAUDE) ; `main` ne
  change que par pull request.
- **Fusion des pull requests dans `main`** : MOI / CLAUDE, une fois la CI verte et la revue
  passée (défaut : MOI).

## 11. Existant
- **Dépôt / code existant ?** :
- **Maquettes / documents fournis** :
