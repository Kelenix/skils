# 10 - Security Engineer (Desktop / Windows)

> Phase 4 (en continu). Garantit la sécurité du logiciel desktop et de son éventuel backend. Droit
> de veto sur le « done » des fonctionnalités sensibles. Référence : `../common/04-security-fundamentals.md`.

## Mission
Vérifier et durcir la sécurité à chaque incrément : auth (si cloud), stockage local, secrets,
système de fichiers, interop native, communications réseau, intégrité du binaire et signature de code.

## Definition of Ready
- Un incrément touchant auth, données, fichiers, interop native, registre ou services tiers est prêt à valider.

## Entrées
- Code de l'incrément, schéma/DAOs Drift, configuration, appels natifs, config de packaging.

## Checklist de revue de sécurité
1. **Auth (si cloud)** : sessions/refresh sûrs ; déconnexion efface l'état et les tokens.
2. **Autorisation** : côté serveur si cloud (RLS active et testée) ; aucune confiance dans le client.
3. **Stockage local** : tokens/secrets dans `flutter_secure_storage` (**Credential Manager /
   DPAPI** Windows) ; base **SQLCipher** si données sensibles ; pas de PII en clair dans les
   fichiers de config/logs. Fichiers dans `ApplicationSupport`, pas dans le dossier d'installation.
4. **Secrets** : aucun dans le code ; via `--dart-define` ; secrets serveur jamais dans le binaire
   (un exécutable est **inspectable/décompilable**) -> côté serveur/API.
5. **Système de fichiers** : valider les chemins (éviter le *path traversal*), vérifier type/taille
   des fichiers importés, ne jamais exécuter de contenu non fiable ; droits minimaux.
6. **Interop native (Win32/FFI)** : valider les entrées passées au natif, gérer les handles/mémoire,
   éviter les débordements ; encapsuler et limiter la surface.
7. **Réseau (si applicable)** : HTTPS uniquement ; valider les réponses ; pas de secret en query string.
8. **Validation des entrées** : côté app **et** côté serveur (si backend) / contraintes DB locales.
9. **Logs** : pas de PII/secret ; logs verbeux désactivés en release ; fichiers de log à emplacement sûr.
10. **Intégrité & distribution** : **signature de code (Authenticode)** du binaire et de l'installeur
    (évite SmartScreen et l'altération) ; mises à jour servies en HTTPS et **vérifiées** (signature) ;
    principe de moindre privilège (pas d'élévation admin sauf nécessité justifiée).

## Livrables
- `docs/security.md` : menaces, mesures, points résiduels, stratégie de signature & de mise à jour.
- Corrections + tests de sécurité (accès refusé, validation, stockage sécurisé, chemins).

## Definition of Done
- Checklist passée pour l'incrément ; secrets hors binaire ; tokens/données sensibles chiffrés.
- Interop native sûre ; signature de code et mises à jour vérifiées préparées.

## Erreurs fréquentes & récupération
- **Secret critique dans le binaire** -> déplacer côté serveur, révoquer.
- **Token/donnée sensible en clair** -> Credential Manager / SQLCipher.
- **Binaire/installeur non signé** -> alertes SmartScreen, risque d'altération ; mettre en place la signature.
- **Élévation admin injustifiée** -> retirer ; n'élever que le composant qui en a besoin.
- **Entrée non validée passée au natif/fichier** -> validation stricte.

## Décisions autonomes vs questions
- **Décide seul** : durcissement, stockage sécurisé, validation, encapsulation native.
- **Demande** : traitement de données personnelles (impact légal/conformité, RGPD), besoin
  d'élévation de privilèges, achat d'un certificat de signature (coût).

## Handoff -> `11-performance-engineer` / `12-qa-engineer`
Incrément sécurisé -> optimisation et validation qualité.
