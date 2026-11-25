# CarGo 🚗

Application mobile de covoiturage — projet SUP'COM 2026/2027 (Développement d'applications mobiles).

**Équipe** : Adem · Mouhamed Ali · Hedi & Youssef — travail en équipe, à égalité.

| Couche | Techno |
|--------|--------|
| Frontend | Flutter / Dart (`app/`) |
| Backend | Firebase Cloud Functions TypeScript (`functions/`), Auth, Storage, Cloud Messaging |
| Base de données | MongoDB Atlas (NoSQL) |

## Démarrer
```powershell
git clone https://github.com/ademyoussfi52-lang/cargo-app.git
cd cargo-app
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
cd app; flutter run
```

## Développer en local (sans Atlas ni projet Firebase)
```powershell
# terminal 1 — MongoDB local
npm --prefix functions run mongo-local
# terminal 2 — émulateurs Firebase (Auth + Functions + Storage)
npm --prefix functions run emulateurs
# terminal 3 — vérifier que tout le backend marche
npm --prefix functions run smoke
# données de test (5 trajets autour de Tunis)
$env:MONGODB_URI="mongodb://127.0.0.1:27017"; npm --prefix functions run seed; npm --prefix functions run indexes
# l'app branchée sur les émulateurs
cd app; flutter run --dart-define=EMULATEURS=true
```
Interface des émulateurs : http://127.0.0.1:4000. Storage (photos CIN/permis) demande Java 21+ : le script utilise automatiquement celui d'Android Studio.

## Documents
- [docs/REPARTITION.md](docs/REPARTITION.md) — qui fait quoi, étape par étape
- [docs/WORKFLOW.md](docs/WORKFLOW.md) — branches, commits, PR, synchronisation
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — architecture et contrat des fonctions
- [CLAUDE.md](CLAUDE.md) — règles suivies par Claude Code (skills, conventions)
