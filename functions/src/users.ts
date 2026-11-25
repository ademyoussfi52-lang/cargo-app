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

/** « Hedi Trigui » → « Hedi T. » (on n'affiche pas le nom complet des passagers). */
const nomCourt = (u: any) => (u ? `${u.prenom} ${String(u.nom ?? "").charAt(0).toUpperCase()}.`.trim() : "Passager");

/**
 * Profil visible par les autres (écrans « Profil » et « Profil conducteur ») :
 * jamais le téléphone. Sans `id` → son propre profil.
 */
export const profilPublic = onCall(opts, async (req) => {
  const moi = uid(req);
  const id: string = req.data?.id || moi;
  const d = await db();
  const u: any = await d.collection(COL.utilisateurs).findOne({ _id: id as never });
  if (!u) throw new HttpsError("not-found", "Profil introuvable.");

  const trajetIds = (await d.collection(COL.trajets).find({ conducteurId: id }, { projection: { _id: 1 } }).toArray())
    .map((t) => String(t._id));
  const avis = await d.collection(COL.avis).find({ trajetId: { $in: trajetIds } }).sort({ date: -1 }).limit(20).toArray();
  const auteurs = await d.collection(COL.utilisateurs)
    .find({ _id: { $in: avis.map((a) => a.passagerId) as never[] } }).toArray();
  const parId = new Map(auteurs.map((a: any) => [a._id, a]));

  return {
    id,
    nom: u.nom,
    prenom: u.prenom,
    estVerifie: !!u.estVerifie,
    noteMoyenne: u.noteMoyenne ?? 0,
    nbAvis: u.nbAvis ?? 0,
    nbTrajets: trajetIds.length,
    membreDepuis: (u.creeLe ? new Date(u.creeLe) : new Date()).toISOString(),
    avis: avis.map((a) => ({
      auteur: nomCourt(parId.get(a.passagerId)),
      note: a.note,
      commentaire: a.commentaire ?? "",
      date: new Date(a.date).toISOString(),
    })),
  };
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
