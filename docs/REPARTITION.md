# Répartition du travail — CarGo

3 comptes GitHub : **A = Adem** (lead), **B = Mouhamed Ali**, **C = Hedi & Youssef** (compte partagé).
Chaque dev possède un module complet (écrans Flutter + fonctions serveur + tests) → peu de conflits.

## Étape 0 — Mise en place (tous, jour 1)
| Qui | Tâche |
|-----|-------|
| Tous | Cloner le dépôt, lancer `scripts/setup.ps1`, vérifier `flutter analyze` + `flutter test` OK |
| A | Créer le projet Firebase `cargo-supcom` (plan Blaze), activer Auth (e-mail/mot de passe), Storage, Messaging ; `flutterfire configure` → remplace `lib/firebase_options.dart` ; inviter B et C dans la console Firebase |
| A | Créer le cluster MongoDB Atlas (M0 gratuit), utilisateur BD, `firebase functions:secrets:set MONGODB_URI` ; partager le lien en privé (jamais dans Git) |
| B | Créer les index MongoDB : `2dsphere` sur `trajets.departGeo` et `trajets.arriveeGeo` |
| C | Créer le projet de test FCM, vérifier la réception d'une notification de test |

➡️ **Sync** : tout le monde fait `git pull --rebase origin main`.

## Étape 1 — Interfaces statiques (données fictives)
| A — Adem | B — Mouhamed Ali | C — Hedi & Youssef |
|----------|------------------|--------------------|
| Connexion, Inscription | Accueil (Chercher / Publier) | Feuille « Mode de paiement » |
| Profil, Profil conducteur | Carte (choisir départ/arrivée) | Demandes reçues (accepter/refuser) |
| Vérification (CIN + permis recto/verso) | Offres : « Toutes » / « Pour mon trajet » | Notation (étoiles + commentaire) |

Référence visuelle : maquettes semaine 3. Composants communs : `OfferCard`, `CargoButton`.
➡️ **Sync** après merge de chaque PR.

## Étape 2 — Backend + base de données
| A | B | C |
|---|---|---|
| `users.ts` : creerProfil, monProfil, soumettreDocuments (+ upload Storage) | `trajets.ts` : publierTrajet, listerOffres, rechercherTrajets (requête géo) | `demandes.ts`, `avis.ts`, `notifications.ts` (FCM + historique) |

Tester avec l'émulateur : `firebase emulators:start`.
➡️ **Sync**.

## Étape 3 — Branchement app ↔ backend
| A | B | C |
|---|---|---|
| Firebase Auth réel, garde de route (non connecté → /connexion), redirection vers Vérification si `VERIFICATION_REQUISE` | Publier/rechercher réels, carte flutter_map avec position | Envoi demande + paiement, accepter/refuser, notation après trajet, token FCM enregistré |

➡️ **Sync**.

## Étape 4 — Tests, finitions, démo
| A | B | C |
|---|---|---|
| CI GitHub Actions verte, tests auth/profil, build APK | Tests offres/recherche, états vides et erreurs | Tests demandes/avis, notifications en avant-plan |

Démo finale : scénario complet passager + conducteur (2 téléphones / émulateurs).

## Correspondance cas d'utilisation → responsable
- S'inscrire, Se connecter, Gérer profil, Vérifier identité (CIN + permis) → **A**
- Publier un trajet, Rechercher un trajet, Consulter les offres, Choisir sur la carte → **B**
- Demander une place, Choisir le mode de paiement, Accepter/Refuser une demande, Noter un trajet, Recevoir notifications → **C**
