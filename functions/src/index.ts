// Point d'entrée des Cloud Functions CarGo.
import { initializeApp } from "firebase-admin/app";
initializeApp();

export {
  creerProfil, monProfil, profilPublic, soumettreDocuments, inscription, connexionTelephone, supprimerCompte,
} from "./users"; // Dev A
export { demanderNouveauMotDePasse, pageNouveauMotDePasse } from "./mot-de-passe"; // Dev A
export { publierTrajet, listerOffres, rechercherTrajets, trajetParId } from "./trajets"; // Dev B
export { creerDemande, demandesRecues, accepterDemande, refuserDemande } from "./demandes"; // Dev C
export { creerAvis } from "./avis"; // Dev C
export { monHistorique } from "./historique"; // Dev C
