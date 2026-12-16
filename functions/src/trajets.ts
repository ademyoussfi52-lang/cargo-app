// Responsable : Dev B (Mouhamed Ali) — publier, rechercher, lister les offres.
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { ObjectId } from "mongodb";
import { COL, db, opts, uid } from "./db";
import { delegationDe, gouvernoratDe } from "./gouvernorats";

type Lieu = { adresse: string; latitude: number; longitude: number };
const point = (l: Lieu) => ({ type: "Point", coordinates: [l.longitude, l.latitude] });
const RAYON_KM = 3; // distance max entre le point demandé et le point du trajet

// Règles d'une publication (les mêmes limites que l'appli : 1 à 8 places, 60 jours à l'avance).
export const PLACES_MAX = 8;
export const PRIX_MAX = 200; // DT par place
export const JOURS_MAX = 61; // un jour de marge sur les 60 jours du calendrier de l'appli
export const DISTANCE_MIN_KM = 0.5; // départ et arrivée distincts
const TOLERANCE_HORLOGE_MS = 2 * 60_000; // horloge du téléphone un peu en retard

/**
 * Codes renvoyés (message d'une HttpsError « invalid-argument »), traduits par l'appli :
 * LIEU_INVALIDE, LIEUX_TROP_PROCHES, DATE_INVALIDE, DATE_PASSEE, DATE_TROP_LOINTAINE,
 * PLACES_INVALIDES, PRIX_INVALIDE.
 */
const refuser = (code: string) => new HttpsError("invalid-argument", code);

/** Garde seulement { adresse, latitude, longitude } valides (rien d'autre n'entre dans la base). */
export function lieuValide(l: unknown): Lieu {
  const x = (l ?? {}) as Record<string, unknown>;
  const adresse = typeof x.adresse === "string" ? x.adresse.trim() : "";
  const { latitude, longitude } = x;
  if (!adresse || adresse.length > 200
    || typeof latitude !== "number" || !Number.isFinite(latitude) || Math.abs(latitude) > 90
    || typeof longitude !== "number" || !Number.isFinite(longitude) || Math.abs(longitude) > 180) {
    throw refuser("LIEU_INVALIDE");
  }
  return { adresse, latitude, longitude };
}

/** Distance à vol d'oiseau en km (formule de haversine). */
export function distanceKm(a: Lieu, b: Lieu): number {
  const rad = (d: number) => (d * Math.PI) / 180;
  const h = Math.sin(rad(b.latitude - a.latitude) / 2) ** 2
    + Math.cos(rad(a.latitude)) * Math.cos(rad(b.latitude)) * Math.sin(rad(b.longitude - a.longitude) / 2) ** 2;
  return 2 * 6371 * Math.asin(Math.sqrt(h));
}

/** Vérifie une publication ; renvoie les valeurs propres à enregistrer. */
export function publicationValide(data: any, maintenant = Date.now()) {
  const depart = lieuValide(data?.depart);
  const arrivee = lieuValide(data?.arrivee);
  if (distanceKm(depart, arrivee) < DISTANCE_MIN_KM) throw refuser("LIEUX_TROP_PROCHES");

  const date = typeof data?.dateHeure === "string" ? new Date(data.dateHeure) : new Date(NaN);
  if (Number.isNaN(date.getTime())) throw refuser("DATE_INVALIDE");
  if (date.getTime() < maintenant - TOLERANCE_HORLOGE_MS) throw refuser("DATE_PASSEE");
  if (date.getTime() > maintenant + JOURS_MAX * 86_400_000) throw refuser("DATE_TROP_LOINTAINE");

  const places = data?.places;
  if (!Number.isInteger(places) || places < 1 || places > PLACES_MAX) throw refuser("PLACES_INVALIDES");
  const prix = data?.prix;
  if (typeof prix !== "number" || !Number.isFinite(prix) || prix < 0 || prix > PRIX_MAX) {
    throw refuser("PRIX_INVALIDE");
  }
  return { depart, arrivee, dateHeure: date, places, prix: Math.round(prix * 100) / 100 };
}

/** Ajoute nom / note du conducteur pour l'affichage des cartes d'offre. */
export async function avecConducteur(trajets: any[]) {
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
  const { depart, arrivee, dateHeure, places, prix } = publicationValide(req.data);
  const d = await db();
  const u = await d.collection(COL.utilisateurs).findOne({ _id: id as never });
  // 1re publication : l'appli doit d'abord afficher l'écran de vérification (CIN + permis).
  if (!u?.estVerifie) throw new HttpsError("failed-precondition", "VERIFICATION_REQUISE");
  const r = await d.collection(COL.trajets).insertOne({
    conducteurId: id, depart, arrivee, departGeo: point(depart), arriveeGeo: point(arrivee),
    // Gouvernorats (Ariana, Monastir…) et délégations (Sakiet Ezzit…) : la recherche les compare,
    // pas seulement les points exacts.
    departGouvernorat: gouvernoratDe(depart), arriveeGouvernorat: gouvernoratDe(arrivee),
    departDelegation: delegationDe(depart), arriveeDelegation: delegationDe(arrivee),
    dateHeure, placesLibres: places, prixParPlace: prix, statut: "PUBLIE", creeLe: new Date(),
  });
  return { id: String(r.insertedId) };
});

/** Page Offres, onglet « Toutes ». */
/** Jour calendaire en Tunisie, ex. "2026-12-16" (les serveurs tournent en UTC). */
function jourTunis(d: Date): string {
  return d.toLocaleDateString("fr-CA", { timeZone: "Africa/Tunis" });
}

/** Ordre des offres : par jour (le plus proche d'abord), puis note du conducteur
 *  (la meilleure d'abord), puis heure de départ. */
export function trierOffres<T extends { dateHeure: string; conducteurNote: number }>(offres: T[]): T[] {
  return offres.sort((a, b) => {
    const da = new Date(a.dateHeure), db = new Date(b.dateHeure);
    const parJour = jourTunis(da).localeCompare(jourTunis(db));
    if (parJour !== 0) return parJour;
    if (b.conducteurNote !== a.conducteurNote) return b.conducteurNote - a.conducteurNote;
    return da.getTime() - db.getTime();
  });
}

export const listerOffres = onCall(opts, async (req) => {
  uid(req);
  const t = await (await db()).collection(COL.trajets)
    .find({ statut: "PUBLIE", dateHeure: { $gte: new Date() }, placesLibres: { $gt: 0 } })
    .sort({ dateHeure: 1 }).limit(100).toArray();
  return trierOffres(await avecConducteur(t));
});

/**
 * Page Offres, onglet « Pour mon trajet », triés par note. Un trajet convient si :
 * - entre deux gouvernorats : il va du même gouvernorat au même gouvernorat
 *   (SUP'COM → Monastir trouve Ghazala → Sahline) ;
 * - dans un seul gouvernorat : il va de la même délégation à la même délégation
 *   (Sakiet Ezzit → Menzel Chaker ne montre pas tous les trajets à l'intérieur de Sfax) ;
 * - ou son départ ET son arrivée sont à moins de 3 km de ceux demandés (utile près d'une frontière,
 *   ex. Ariana / Tunis).
 */
export const rechercherTrajets = onCall(opts, async (req) => {
  uid(req);
  const depart = lieuValide(req.data?.depart);
  const arrivee = lieuValide(req.data?.arrivee);
  const r = RAYON_KM / 6378.1; // radians
  const proches = {
    departGeo: { $geoWithin: { $centerSphere: [[depart.longitude, depart.latitude], r] } },
    arriveeGeo: { $geoWithin: { $centerSphere: [[arrivee.longitude, arrivee.latitude], r] } },
  };
  const t = await (await db()).collection(COL.trajets).find({
    statut: "PUBLIE", dateHeure: { $gte: new Date() }, placesLibres: { $gt: 0 },
    $or: [proches, ...memesZones(depart, arrivee)],
  }).limit(200).toArray();
  const res = await avecConducteur(t);
  return trierOffres(res);
});

/** Filtre « même zone de départ et d'arrivée » ; vide hors de Tunisie (seuls les points proches comptent). */
function memesZones(depart: Lieu, arrivee: Lieu): object[] {
  const gDepart = gouvernoratDe(depart);
  const gArrivee = gouvernoratDe(arrivee);
  if (!gDepart || !gArrivee) return [];
  if (gDepart !== gArrivee) return [{ departGouvernorat: gDepart, arriveeGouvernorat: gArrivee }];
  // Même gouvernorat : le gouvernorat ne trie plus rien, on compare les délégations.
  return [{ departDelegation: delegationDe(depart), arriveeDelegation: delegationDe(arrivee) }];
}

/** Un trajet par son id, avec son conducteur (écran « Notez votre trajet »). */
export const trajetParId = onCall(opts, async (req) => {
  uid(req);
  const t = await (await db()).collection(COL.trajets).findOne({ _id: _id(req.data?.id) });
  if (!t) throw new HttpsError("not-found", "Trajet introuvable.");
  return (await avecConducteur([t]))[0];
});

export const _id = (s: string) => {
  try { return new ObjectId(s); } catch { throw new HttpsError("invalid-argument", "Identifiant invalide."); }
};
