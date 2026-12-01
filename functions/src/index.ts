// Point d'entrée des Cloud Functions CarGo.
import { initializeApp } from "firebase-admin/app";
initializeApp();

export {
  creerProfil, monProfil, profilPublic, soumettreDocuments, inscription, connexionTelephone, demanderNouveauMotDePasse,
} from "./users"; // Dev A
export { publierTrajet, listerOffres, rechercherTrajets } from "./trajets"; // Dev B
export { creerDemande, demandesRecues, accepterDemande, refuserDemande } from "./demandes"; // Dev C
export { creerAvis } from "./avis"; // Dev C
