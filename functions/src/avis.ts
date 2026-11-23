// Responsable : Dev C (Hedi & Youssef) — notation d'un trajet par un passager.
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { COL, db, opts, uid } from "./db";
import { _id } from "./trajets";

export const creerAvis = onCall(opts, async (req) => {
  const passagerId = uid(req);
  const { trajetId, note, commentaire = "" } = req.data ?? {};
  if (!Number.isInteger(note) || note < 1 || note > 5) throw new HttpsError("invalid-argument", "note entre 1 et 5.");
  const d = await db();
  const t = await d.collection(COL.trajets).findOne({ _id: _id(trajetId) });
  if (!t) throw new HttpsError("not-found", "Trajet introuvable.");
  // aVoyage : le passager avait une demande acceptée sur ce trajet
  const aVoyage = await d.collection(COL.demandes).findOne({ trajetId, passagerId, statut: "ACCEPTEE" });
  if (!aVoyage) throw new HttpsError("permission-denied", "Vous n'avez pas voyagé sur ce trajet.");
  if (await d.collection(COL.avis).findOne({ trajetId, passagerId })) {
    throw new HttpsError("already-exists", "Trajet déjà noté.");
  }
  await d.collection(COL.avis).insertOne({ trajetId, passagerId, note, commentaire, date: new Date() });
  // mettreAJourNote : recalcul de la moyenne du conducteur
  const c: any = await d.collection(COL.utilisateurs).findOne({ _id: t.conducteurId });
  const nb = (c?.nbAvis ?? 0) + 1;
  const moyenne = ((c?.noteMoyenne ?? 0) * (nb - 1) + note) / nb;
  await d.collection(COL.utilisateurs).updateOne({ _id: t.conducteurId }, { $set: { noteMoyenne: moyenne, nbAvis: nb } });
  return { ok: true };
});
