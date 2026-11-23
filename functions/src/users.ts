// Responsable : Dev A (Adem) — Auth, profil, vérification CIN + permis.
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { COL, db, opts, uid } from "./db";

export const creerProfil = onCall(opts, async (req) => {
  const id = uid(req);
  const { nom, prenom, telephone } = req.data ?? {};
  if (!nom || !prenom || !telephone) throw new HttpsError("invalid-argument", "nom, prenom et telephone requis.");
  await (await db()).collection(COL.utilisateurs).updateOne(
    { _id: id as never },
    { $setOnInsert: { estVerifie: false, noteMoyenne: 0, nbAvis: 0, creeLe: new Date() }, $set: { nom, prenom, telephone } },
    { upsert: true },
  );
  return { ok: true };
});

export const monProfil = onCall(opts, async (req) => {
  const id = uid(req);
  const u = await (await db()).collection(COL.utilisateurs).findOne({ _id: id as never });
  if (!u) throw new HttpsError("not-found", "Profil introuvable.");
  return { ...u, id };
});

/** 1re publication : enregistre les photos (chemins Firebase Storage) et marque le conducteur comme vérifié. */
export const soumettreDocuments = onCall(opts, async (req) => {
  const id = uid(req);
  const docs = (req.data?.documents ?? {}) as Record<string, string>;
  const requis = ["cinRecto", "cinVerso", "permisRecto", "permisVerso"];
  if (!requis.every((k) => typeof docs[k] === "string")) {
    throw new HttpsError("invalid-argument", `Documents requis : ${requis.join(", ")}.`);
  }
  const d = await db();
  await d.collection(COL.documents).insertMany([
    { conducteurId: id, type: "CIN", photoRecto: docs.cinRecto, photoVerso: docs.cinVerso, dateEnvoi: new Date() },
    { conducteurId: id, type: "PERMIS", photoRecto: docs.permisRecto, photoVerso: docs.permisVerso, dateEnvoi: new Date() },
  ]);
  // TODO(Dev A): vérification manuelle / automatique avant de passer estVerifie à true.
  await d.collection(COL.utilisateurs).updateOne({ _id: id as never }, { $set: { estVerifie: true } });
  return { ok: true };
});
