# Architecture CarGo

```
 App Flutter (app/)                    Firebase                         MongoDB Atlas
 ┌───────────────────┐  Auth (jeton)  ┌──────────────────────┐  driver  ┌──────────────┐
 │ features/* (UI)   │ ─────────────► │ Cloud Functions v2   │ ───────► │ base « cargo »│
 │ core/services/    │  httpsCallable │ functions/src/*.ts   │          │ utilisateurs │
 │   backend.dart    │ ◄───────────── │ (europe-west1)       │          │ trajets      │
 └───────────────────┘                └──────────────────────┘          │ demandes     │
        │  photos CIN/permis                    │ push                   │ avis         │
        └──────────► Firebase Storage           └──► Cloud Messaging     │ notifications│
                                                                          │ documentsVerification │
                                                                          └──────────────┘
```

- L'app ne parle **jamais** directement à MongoDB : tout passe par les fonctions (sécurité, secret côté serveur).
- Identité = `uid` Firebase Auth, utilisé comme `_id` dans `utilisateurs`.
- Un seul document utilisateur (passager ET conducteur, généralisation du diagramme de classes) ; `estVerifie` devient vrai après l'envoi CIN + permis (1re publication).
- Lieux : `{adresse, latitude, longitude}` + champs GeoJSON `departGeo`/`arriveeGeo` (index `2dsphere`) pour « Pour mon trajet ».

## Fonctions (contrat app ↔ serveur)
| Callable | Entrée | Sortie | Dev |
|----------|--------|--------|-----|
| `creerProfil` | nom, prenom, telephone | ok | A |
| `monProfil` | — | Utilisateur | A |
| `soumettreDocuments` | documents{cinRecto, cinVerso, permisRecto, permisVerso} (chemins Storage) | ok | A |
| `publierTrajet` | depart, arrivee (Lieu), dateHeure (ISO), places, prix | id — erreur `VERIFICATION_REQUISE` si non vérifié | B |
| `listerOffres` | — | Trajet[] | B |
| `rechercherTrajets` | depart, arrivee | Trajet[] triés par note | B |
| `creerDemande` | trajetId, modePaiement (ESPECES/CARTE) | id | C |
| `demandesRecues` | — | Demande[] | C |
| `accepterDemande` / `refuserDemande` | demandeId | ok | C |
| `creerAvis` | trajetId, note (1-5), commentaire | ok | C |

Toute modification de ce contrat = PR qui touche à la fois `functions/src` et `lib/core/services/backend.dart` + `lib/models`.

> Les Cloud Functions qui appellent un service externe (MongoDB Atlas) nécessitent le **plan Blaze** (paiement à l'usage, quota gratuit largement suffisant pour le projet ; définir une alerte budget à 1 $).
