# CarGo — instructions pour Claude Code (partagées par toute l'équipe)

Application de covoiturage (projet SUP'COM 2026/2027, module Développement d'applications mobiles).

## Stack
- `app/` — Flutter 3.47 / Dart 3.13 (Android, iOS, Web). go_router, flutter_map (OpenStreetMap).
- `functions/` — Firebase Cloud Functions v2 en TypeScript (callables `onCall`, région `europe-west1`).
- Base de données : **MongoDB Atlas** (base `cargo`), accédée UNIQUEMENT depuis `functions/` (jamais depuis l'app).
- Firebase : Auth (connexion), Storage (photos CIN/permis), Cloud Messaging (notifications).

## Qui fait quoi (ne modifie pas les modules des autres sans PR)
| Dev | Dossiers app | Fichiers functions |
|-----|--------------|--------------------|
| **A — Adem** | `lib/features/auth`, `lib/features/profil` | `src/users.ts` |
| **B — Mouhamed Ali** | `lib/features/trajets` | `src/trajets.ts` |
| **C — Hedi & Youssef** | `lib/features/demandes`, `lib/features/avis` | `src/demandes.ts`, `src/avis.ts`, `src/notifications.ts` |

**Fichiers PARTAGÉS** (changer seulement via une petite PR dédiée, prévenir l'équipe) :
`app/pubspec.yaml`, `lib/core/**` (thème, router, widgets, backend.dart), `lib/models/**`, `functions/src/db.ts`, `functions/src/index.ts`, `functions/package.json`.

## Règles Git (obligatoires)
1. Avant de commencer : `git switch main && git pull --rebase origin main`, puis `git switch -c feat/<module>/<description>`.
2. Commits petits, format Conventional Commits en français : `feat(trajets): ajouter la carte de recherche`.
3. À la fin de chaque tâche : `git pull --rebase origin main`, vérifier (voir ci-dessous), `git push -u origin <branche>`, ouvrir une PR (`gh pr create`).
4. Ne jamais ajouter de ligne `Co-Authored-By: Claude` ni de mention « Generated with Claude Code » dans les commits et les PR.
5. Jamais de `git push --force` sur `main`. Jamais de commit direct sur `main`.
6. Après chaque merge sur main, **tout le monde** fait `git pull --rebase origin main` (script `scripts/sync.ps1`).

## Dev local
Backend complet en local : `npm --prefix functions run mongo-local` + `npm --prefix functions run emulateurs`, test de bout en bout `npm --prefix functions run smoke`. App : `flutter run --dart-define=EMULATEURS=true`. Toute nouvelle fonction backend doit être ajoutée à `functions/scripts/smoke.ts`.

## Tâches
Les tâches sont des issues GitHub (labels `dev-A Adem`, `dev-B Mouhamed Ali`, `dev-C Hedi-Youssef`, jalons Étape 0 à 4). Mentionner `Closes #<n>` dans la PR.

## Vérifications avant chaque push
```
cd app && flutter analyze && flutter test
cd functions && npm run build
```
Ne jamais déclarer une tâche terminée si une de ces commandes échoue.
**Formatage : `dart format` uniquement sur les fichiers que tu as modifiés** (ex. `dart format lib/features/profil test/profil_test.dart`), jamais sur tout `lib/` : reformater les fichiers des autres crée des conflits.

## Conventions de code
- Interface en **français** (textes, noms de classes métier : `Trajet`, `Demande`, `Avis`, `Utilisateur`…), cohérent avec le diagramme de classes.
- Couleurs et polices : seulement via `CargoColors` / `CargoTheme` (`lib/core/theme/app_theme.dart`). Thème sombre, vert `#2FE07A`.
- Appels serveur : seulement via `Backend.instance` (`lib/core/services/backend.dart`). Les noms des callables doivent correspondre exactement aux exports de `functions/src/index.ts`.
- Enums échangés en UPPER_SNAKE (`EN_ATTENTE`, `ESPECES`…) via `EnumJson`.
- Navigation : routes déclarées dans `lib/core/router/app_router.dart` (`Routes.*`), utiliser `context.go/push`.
- Un test widget ou unitaire par écran/fonction métier ajoutée (`app/test/`).

## Secrets — INTERDIT de committer
Lien MongoDB, clés de service, `.env`, `google-services.json`. Le lien MongoDB est un secret Firebase :
`firebase functions:secrets:set MONGODB_URI`. Pour le MCP MongoDB, chacun définit la variable d'environnement `MDB_MCP_CONNECTION_STRING` sur sa machine.

## Skills du projet (dans `.claude/skills/`, utilise-les)
- Flutter : `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-implement-json-serialization`, `flutter-add-widget-test`, `flutter-fix-layout-issues`, `flutter-build-responsive-layout`
- Dart : `dart-run-static-analysis`, `dart-fix-runtime-errors`, `dart-resolve-package-conflicts`, `dart-add-unit-test`
- Firebase : `firebase-basics`, `firebase-auth-basics`, `firebase-security-rules-auditor`
- MongoDB : `mongodb-connection`, `mongodb-schema-design`, `mongodb-query-optimizer`, `mongodb-mcp-setup`
- Git : `git-workflow-and-versioning`

## Référence
Diagrammes (cas d'utilisation, classes, séquences) et maquettes : voir `docs/`. Répartition détaillée : `docs/REPARTITION.md`.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- `graphify-out/` n'est PAS commité (dans .gitignore) : chacun le reconstruit avec `graphify update .` après un `git pull` (scripts/sync.ps1 le fait).

## Plugins Claude Code de l'équipe (proposés automatiquement via .claude/settings.json)
- **superpowers** : méthode de travail (brainstorming → plan → TDD → vérification avant de dire « fini »).
- **frontend-design** et **ui-ux-pro-max** : qualité visuelle des écrans (à utiliser pour chaque nouvel écran, en gardant le thème CarGo).
- **graphify** (skill du projet) : `/graphify` pour comprendre le code des autres sans tout relire.
