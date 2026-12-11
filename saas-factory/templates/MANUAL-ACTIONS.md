# Actions manuelles

Statuts : `TODO`, `USER_DONE`, `VERIFIED`, `BLOCKED`.

## Exemple

- ID : `M-001`
- Action : ajouter le secret `VPS_DEPLOY_KEY` dans GitHub Actions.
- Pourquoi : authentifier le compte de déploiement dédié.
- Étapes exactes : ouvrir Settings -> Secrets and variables -> Actions -> New repository secret ; nommer `VPS_DEPLOY_KEY` ; charger la clé privée dédiée via le champ secret ; ne pas la copier dans le dépôt ni dans ce fichier.
- Service ou écran : dépôt GitHub convenu, paramètres Actions.
- Échéance : avant production.
- Tâches dépendantes : `T-DEPLOY-01`.
- Travaux pouvant continuer : CI, runbook et tests locaux.
- Méthode de vérification : vérifier uniquement que le secret nommé existe et lancer le contrôle SSH prévu sans afficher sa valeur.
- Statut : `TODO`

---

Ajouter une entrée par action : ID, Action, Pourquoi, Étapes exactes, Service/écran, Échéance (`maintenant` / `avant intégration` / `avant production`), Tâches dépendantes, Travaux pouvant continuer, Méthode de vérification, Statut.
