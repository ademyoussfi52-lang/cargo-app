<p align="center">
  <img src="docs/readme/hero.svg" width="100%" alt="CarGo — application mobile de covoiturage : partager la route, partager les frais">
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white">
  <img alt="Firebase" src="https://img.shields.io/badge/Firebase-Auth%20·%20Functions%20·%20Storage-DD2C00?logo=firebase&logoColor=white">
  <img alt="TypeScript" src="https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white">
  <img alt="MongoDB" src="https://img.shields.io/badge/MongoDB-47A248?logo=mongodb&logoColor=white">
  <img alt="Android" src="https://img.shields.io/badge/Android-34A853?logo=android&logoColor=white">
</p>

**CarGo** met en relation des **conducteurs** qui ont des places libres et des **passagers** qui font le même trajet.
Le conducteur publie son trajet, le passager le trouve sur la carte et envoie une demande, puis il note le conducteur après la route.
Moins de frais pour chacun, et moins de voitures sur la route.

## Aperçu

<p align="center">
  <img src="docs/readme/apercu.png" width="100%" alt="Cinq écrans de CarGo sur un téléphone Android : connexion, accueil avec la carte, liste des offres, détail d'un trajet avec son itinéraire, choix du mode de paiement">
</p>

## Sommaire

- [Fonctionnalités](#fonctionnalités)
- [Comment ça marche](#comment-ça-marche)
- [Architecture](#architecture)
- [Lancer le projet](#lancer-le-projet)
- [Tests](#tests)
- [Organisation du dépôt](#organisation-du-dépôt)
- [Équipe](#équipe)

## Fonctionnalités

**Compte**
- Inscription avec nom, téléphone, e-mail et mot de passe ; connexion avec le **numéro de téléphone**.
- Mot de passe oublié : un **e-mail CarGo** envoie un lien pour choisir un nouveau mot de passe.
- Profil avec la note moyenne et les avis reçus ; suppression du compte (mot de passe redemandé).
- **Un seul compte** : chaque utilisateur peut être passager ou conducteur.

**Passager**
- Rechercher un trajet : départ et arrivée **sur la carte** (OpenStreetMap, position GPS) ou **par adresse** (gouvernorats et délégations de Tunisie).
- Voir toutes les offres, triées par jour puis par note du conducteur ; les trajets passés sont masqués.
- Consulter le profil d'un conducteur (note, avis, trajets) avant d'envoyer une demande.
- Envoyer une demande en choisissant le mode de paiement : **espèces** ou **carte bancaire**.
- Noter le trajet de 1 à 5 étoiles, avec un commentaire.

**Conducteur**
- Publier un trajet : départ, arrivée, date, heure, nombre de places et prix.
- **Vérification d'identité** au premier trajet : photos de la CIN et du permis (recto et verso).
- Recevoir les demandes et les **accepter ou les refuser** ; chaque acceptation retire une place.

**Pour tous**
- Historique des trajets, menu, paramètres, aide et guide.
- Application en **français, anglais et arabe** (de droite à gauche).

## Comment ça marche

<p align="center">
  <img src="docs/readme/parcours.svg" width="100%" alt="Parcours en cinq étapes : publier un trajet, rechercher, demander une place, accepter ou refuser, noter le trajet">
</p>

## Architecture

<p align="center">
  <img src="docs/readme/architecture.svg" width="100%" alt="L'application Flutter appelle les Cloud Functions, qui lisent et écrivent dans MongoDB ; Firebase Auth, Firebase Storage et Gmail complètent le backend">
</p>

- L'application **ne parle jamais directement à la base de données** : tout passe par les Cloud Functions, qui vérifient qui fait la demande et gardent les secrets côté serveur.
- Chaque appel part de [`backend.dart`](app/lib/core/services/backend.dart) avec le **jeton de connexion** Firebase ; les données circulent en **JSON**.
- L'identifiant Firebase de l'utilisateur sert aussi d'identifiant dans MongoDB.

<details>
<summary><b>Les 19 fonctions du serveur</b></summary>

| Module | Fonctions | Fichier |
|---|---|---|
| Compte | `inscription`, `connexionTelephone`, `creerProfil`, `monProfil`, `profilPublic`, `soumettreDocuments`, `supprimerCompte` | [`users.ts`](functions/src/users.ts) |
| Mot de passe | `demanderNouveauMotDePasse`, `pageNouveauMotDePasse` | [`mot-de-passe.ts`](functions/src/mot-de-passe.ts) |
| Trajets | `publierTrajet`, `listerOffres`, `rechercherTrajets`, `trajetParId` | [`trajets.ts`](functions/src/trajets.ts) |
| Demandes | `creerDemande`, `demandesRecues`, `accepterDemande`, `refuserDemande` | [`demandes.ts`](functions/src/demandes.ts) |
| Avis | `creerAvis` | [`avis.ts`](functions/src/avis.ts) |
| Historique | `monHistorique` | [`historique.ts`](functions/src/historique.ts) |

Le contrat détaillé (entrées, sorties, erreurs) est dans [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).
</details>

## Lancer le projet

Tout tourne **sur un seul PC**, sans compte Firebase ni base en ligne : MongoDB local et émulateurs Firebase.

**Prérequis** : [Flutter](https://docs.flutter.dev/get-started/install) 3.47, [Node.js](https://nodejs.org) 22, Android Studio (téléphone virtuel et Java 21).

**1. Installer**

```powershell
git clone https://github.com/ademyoussfi52-lang/cargo-app.git
cd cargo-app
powershell -ExecutionPolicy Bypass -File scripts\setup.ps1
```

**2. Démarrer le backend** (deux terminaux)

```powershell
# terminal 1 — base MongoDB locale
npm --prefix functions run mongo-local

# terminal 2 — émulateurs Firebase (Auth, Functions, Storage)
npm --prefix functions run emulateurs
```

**3. Ajouter des trajets de démonstration** (facultatif)

```powershell
$env:MONGODB_URI="mongodb://127.0.0.1:27017"
npm --prefix functions run seed
npm --prefix functions run indexes
```

**4. Lancer l'application**

```powershell
cd app
flutter run --dart-define=EMULATEURS=true
```

> [!TIP]
> L'interface des émulateurs est sur http://127.0.0.1:4000 : on y voit les comptes créés et les appels aux fonctions.

> [!NOTE]
> Sur un **vrai téléphone**, le PC et le téléphone doivent être sur le même Wi-Fi, et les émulateurs doivent écouter sur le réseau (`"host": "0.0.0.0"` dans `firebase.json`). Au démarrage, l'application cherche le PC toute seule.

## Tests

```powershell
cd app; flutter test                    # près de 300 tests Flutter (écrans, règles, traductions)
npm --prefix functions run smoke        # parcours complet sur les émulateurs (backend lancé)
```

Chaque pull request passe par **GitHub Actions** : `flutter analyze`, `flutter test` et la compilation des fonctions.

## Organisation du dépôt

```text
app/                     application Flutter
  lib/features/          un dossier par module : auth, profil, trajets, demandes, avis, menu
  lib/core/              services partagés (backend, émulateurs), thème, traductions
  test/                  tests Flutter
functions/               backend : Cloud Functions TypeScript
  src/                   une fonction serveur par cas d'utilisation
  scripts/               MongoDB local, émulateurs, données de démo, test de bout en bout
docs/                    architecture, répartition du travail, workflow Git
```

## Équipe

Projet réalisé **à quatre, à égalité**. Chacun a construit un module complet : écrans Flutter, fonctions serveur et tests.

| Membre | Module |
|---|---|
| **Adem Youssfi** | Compte : inscription, connexion, mot de passe oublié, profil, vérification d'identité, suppression |
| **Mouhamed Ali Beaoui** | Trajets : publier, rechercher, offres, carte et GPS, gouvernorats et délégations |
| **Mohamed Hedi Trigui** | Demandes et mode de paiement : demander, accepter ou refuser, gestion des places |
| **Youssef Jmail** | Notation et historique, menu et paramètres |

Le travail est suivi sur GitHub : **une branche par tâche**, une **pull request** relue pour chaque changement, la CI au vert avant chaque fusion.

- [docs/REPARTITION.md](docs/REPARTITION.md) — qui fait quoi, étape par étape
- [docs/WORKFLOW.md](docs/WORKFLOW.md) — branches, commits, pull requests, synchronisation
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — architecture et contrat des fonctions

<p align="center"><sub>CarGo · covoiturage</sub></p>
