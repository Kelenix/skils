# 06 - Configuration manuelle

À la première dépendance utilisateur, créer une action structurée dans `MANUAL-ACTIONS.md` : ID, action, pourquoi, étapes, service/écran, échéance, dépendances, travaux indépendants, vérification, statut. Vérifier les doublons avant ajout.

Dans `CONFIGURATION.md`, consigner le nom de chaque variable, usage, environnement, secret/public, emplacement sécurisé, dépendance et vérification. `.env.example` ne contient que des valeurs fictives. Jamais de mot de passe, jeton, clé privée ni valeur secrète dans Git, Markdown ou logs.

Quand le statut devient `USER_DONE`, vérifier techniquement lorsque possible et passer `VERIFIED` uniquement avec preuve. Sinon, rester `USER_DONE` avec méthode de vérification à faire.
