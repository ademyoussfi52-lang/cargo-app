// Responsable : Dev C (Hedi & Youssef) — demandes, paiement, notifications.
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { COL, db, opts, uid } from "./db";
import { notifier } from "./notifications";
import { _id, avecConducteur } from "./trajets";

export const creerDemande = onCall(opts, async (req) => {
  const passagerId = uid(req);
  const { trajetId, modePaiement } = req.data ?? {};
  if (!["ESPECES", "CARTE"].includes(modePaiement)) throw new HttpsError("invalid-argument", "modePaiement invalide.");
  const d = await db();
  const t = await d.collection(COL.trajets).findOne({ _id: _id(trajetId) });
  if (!t || t.statut !== "PUBLIE" || t.placesLibres < 1) throw new HttpsError("failed-precondition", "Trajet indisponible.");
  if (t.conducteurId === passagerId) throw new HttpsError("failed-precondition", "Vous êtes le conducteur de ce trajet.");
  const r = await d.collection(COL.demandes).insertOne({
    trajetId: String(t._id), passagerId, conducteurId: t.conducteurId, date: new Date(), statut: "EN_ATTENTE", modePaiement,
  });
  await notifier(t.conducteurId, "Nouvelle demande de trajet", `Un passager souhaite rejoindre votre trajet.`);
  return { id: String(r.insertedId) };
});

/** Demandes reçues par le conducteur connecté (écran « Demandes »), chacune avec son trajet. */
export const demandesRecues = onCall(opts, async (req) => {
  const id = uid(req);
  const d = await db();
  const list = await d.collection(COL.demandes).find({ conducteurId: id }).sort({ date: -1 }).limit(100).toArray();
  const users = await d.collection(COL.utilisateurs).find({ _id: { $in: list.map((x) => x.passagerId) as never[] } }).toArray();
  const nom = new Map(users.map((u: any) => [u._id, `${u.prenom} ${u.nom}`]));
  const ids = [...new Set(list.map((x) => x.trajetId))];
  const trajets = await d.collection(COL.trajets).find({ _id: { $in: ids.map(_id) } }).toArray();
  const trajetDe = new Map((await avecConducteur(trajets)).map((t) => [t.id, t]));
  return list
    .filter((x) => trajetDe.has(x.trajetId)) // trajet supprimé : demande ignorée
    .map(({ _id: i, ...x }) => ({
      ...x, id: String(i), date: x.date.toISOString(), passagerNom: nom.get(x.passagerId) ?? "",
      trajet: trajetDe.get(x.trajetId),
    }));
});

async function repondre(req: any, accepter: boolean) {
  const conducteurId = uid(req);
  const d = await db();
  const dem = await d.collection(COL.demandes).findOne({ _id: _id(req.data?.demandeId) });
  if (!dem || dem.conducteurId !== conducteurId) throw new HttpsError("permission-denied", "Demande introuvable.");
  if (dem.statut !== "EN_ATTENTE") throw new HttpsError("failed-precondition", "Demande déjà traitée.");
  if (accepter) {
    // réserver une place (seulement s'il en reste)
    const r = await d.collection(COL.trajets).updateOne(
      { _id: _id(dem.trajetId), placesLibres: { $gt: 0 } }, { $inc: { placesLibres: -1 } });
    if (r.modifiedCount === 0) throw new HttpsError("failed-precondition", "Plus de place disponible.");
  }
  await d.collection(COL.demandes).updateOne({ _id: dem._id }, { $set: { statut: accepter ? "ACCEPTEE" : "REFUSEE" } });
  await notifier(dem.passagerId, accepter ? "Demande acceptée" : "Demande refusée",
    accepter ? "Votre place est réservée." : "Le conducteur a refusé votre demande.");
  return { ok: true };
}

export const accepterDemande = onCall(opts, (req) => repondre(req, true));
export const refuserDemande = onCall(opts, (req) => repondre(req, false));
