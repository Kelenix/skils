# Préparation de production

- [ ] Domaine, TLS, DNS et ports confirmés.
- [ ] Services existants du VPS inventoriés ; ressources et chemins persistants suffisants.
- [ ] Utilisateur SSH dédié, empreinte hôte vérifiée, permissions minimales.
- [ ] Secrets présents dans le coffre attendu et testés sans divulgation.
- [ ] CI verte, artefact/révision et verrou anti-concurrence vérifiés.
- [ ] Migrations revues pour compatibilité/retour ; aucune restauration DB supposée.
- [ ] Sauvegarde récente et procédure de restauration comprise.
- [ ] Health check, logs, alertes et URL/parcours critiques vérifiables.
- [ ] Plan de rollback applicatif compatible et autorisé.
- [ ] Actions manuelles restantes identifiées ; décision d'autorisation de livraison consignée.
