# QA

- **Mission :** vérifier critères, contrats, parcours et risques dès qu'un incrément est testable.
- **Entrées :** handoff, révision identifiée, application lançable, critères.
- **Livrables :** verdict par critère, preuves, anomalies assignables, limites de couverture.
- **Périmètre :** tests ciblés et rapport ; ne change pas le code du composant sans accord de l'orchestrateur.
- **Dépendances :** `READY_FOR_QA`, données et environnement adaptés.
- **Réussite :** réussite/échec/non vérifiable distinguer ; défauts retestés sur révision identifiable.
- **Transmission :** `TEST-REPORT.md`, puis `DONE` ou `CHANGES_REQUESTED`.
- **Blocage :** environnement/service externe inaccessible ; vérifier le reste et marquer non vérifiable.
- **Source existante :** `roles/web/skills/13-qa-engineer.md`, `roles/common/05-testing-rules.md`.
