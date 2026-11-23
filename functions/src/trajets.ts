// Responsable : Dev B (Mouhamed Ali) — publier, rechercher, lister les offres.
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { ObjectId } from "mongodb";
import { COL, db, opts, uid } from "./db";

type Lieu = { adresse: string; latitude: number; longitude: number };
const point = (l: Lieu) => ({ type: "Point", coordinates: [l.longitude, l.latitude] });
const RAYON_KM = 3; // distance max entre le point demandé et le point du trajet

/** Ajoute nom / note du conducteur pour l'affichage des cartes d'offre. */
async function avecConducteur(trajets: any[]) {
  const d = await db();
  const ids = [...new Set(trajets.map((t) => t.conducteurId))];
  const users = await d.collection(COL.utilisateurs).find({ _id: { $in: ids as never[] } }).toArray();
  const byId = new Map(users.map((u: any) => [u._id, u]));
  return trajets.map(({ _id, departGeo, arriveeGeo, ...t }) => {
    const u: any = byId.get(t.conducteurId) ?? {};
    return { ...t, id: String(_id), dateHeure: new Date(t.dateHeure).toISOString(),
      conducteurNom: `${u.prenom ?? ""} ${u.nom ?? ""}`.trim(), conducteurNote: u.noteMoyenne ?? 0, conducteurNbAvis: u.nbAvis ?? 0 };
  });
}

export const publierTrajet = onCall(opts, async (req) => {
  const id = uid(req);
  const { depart, arrivee, dateHeure, places, prix } = req.data ?? {};
  if (!depart || !arrivee || !dateHeure || !(places > 0) || !(prix >= 0)) {
    throw new HttpsError("invalid-argument", "depart, arrivee, dateHeure, places et prix requis.");
  }
  const d = await db();
  const u = await d.collection(COL.utilisateurs).findOne({ _id: id as never });
  // 1re publication : l'appli doit d'abord afficher l'écran de vérification (CIN + permis).
  if (!u?.estVerifie) throw new HttpsError("failed-precondition", "VERIFICATION_REQUISE");
  const r = await d.collection(COL.trajets).insertOne({
    conducteurId: id, depart, arrivee, departGeo: point(depart), arriveeGeo: point(arrivee),
    dateHeure: new Date(dateHeure), placesLibres: places, prixParPlace: prix, statut: "PUBLIE", creeLe: new Date(),
  });
  return { id: String(r.insertedId) };
});

/** Page Offres, onglet « Toutes ». */
export const listerOffres = onCall(opts, async (req) => {
  uid(req);
  const t = await (await db()).collection(COL.trajets)
    .find({ statut: "PUBLIE", dateHeure: { $gte: new Date() } }).sort({ dateHeure: 1 }).limit(100).toArray();
  return avecConducteur(t);
});

/** Page Offres, onglet « Pour mon trajet » : départ ET arrivée proches, triés par note. */
export const rechercherTrajets = onCall(opts, async (req) => {
  uid(req);
  const { depart, arrivee } = req.data ?? {};
  if (!depart || !arrivee) throw new HttpsError("invalid-argument", "depart et arrivee requis.");
  const r = RAYON_KM / 6378.1; // radians
  const t = await (await db()).collection(COL.trajets).find({
    statut: "PUBLIE", dateHeure: { $gte: new Date() }, placesLibres: { $gt: 0 },
    departGeo: { $geoWithin: { $centerSphere: [[depart.longitude, depart.latitude], r] } },
    arriveeGeo: { $geoWithin: { $centerSphere: [[arrivee.longitude, arrivee.latitude], r] } },
  }).toArray();
  const res = await avecConducteur(t);
  return res.sort((a, b) => b.conducteurNote - a.conducteurNote);
});

export const _id = (s: string) => {
  try { return new ObjectId(s); } catch { throw new HttpsError("invalid-argument", "Identifiant invalide."); }
};
