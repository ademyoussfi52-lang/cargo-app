// Connexion MongoDB (Atlas) partagée par toutes les fonctions.
// FICHIER PARTAGÉ. Le lien de connexion est un SECRET Firebase, jamais dans le code :
//   firebase functions:secrets:set MONGODB_URI
import { defineSecret } from "firebase-functions/params";
import { HttpsError, CallableRequest } from "firebase-functions/v2/https";
import { Db, MongoClient } from "mongodb";

export const MONGODB_URI = defineSecret("MONGODB_URI");
let client: MongoClient | null = null;

export async function db(): Promise<Db> {
  if (!client) {
    client = new MongoClient(MONGODB_URI.value());
    await client.connect();
  }
  return client.db("cargo");
}

/** Collections (une par entité du diagramme de classes). */
export const COL = {
  utilisateurs: "utilisateurs",
  documents: "documentsVerification",
  trajets: "trajets",
  demandes: "demandes",
  avis: "avis",
  notifications: "notifications",
} as const;

/** Renvoie l'uid de l'utilisateur connecté, ou refuse l'appel. */
export function uid(req: CallableRequest): string {
  if (!req.auth) throw new HttpsError("unauthenticated", "Connexion requise.");
  return req.auth.uid;
}

/** Options communes : région Europe + accès au secret MongoDB. */
export const opts = { region: "europe-west1", secrets: [MONGODB_URI] };
