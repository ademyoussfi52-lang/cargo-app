// Responsable : Dev C (Hedi & Youssef) — historique de l'utilisateur (menu ☰ › Historique).
import { onCall } from "firebase-functions/v2/https";
import { COL, db, opts, uid } from "./db";
import { _id, avecConducteur } from "./trajets";

const MAX = 100; // éléments par liste (les plus récents)

/**
 * Historique de l'utilisateur connecté, du plus récent au plus ancien :
 * - passager : ses demandes (en attente, acceptées ET refusées), chacune avec son trajet ;
 * - conducteur : ses trajets publiés, chacun avec ses passagers acceptés.
 */
export const monHistorique = onCall(opts, async (req) => {
  const id = uid(req);
  const d = await db();
  const [demandes, mesTrajets] = await Promise.all([
    d.collection(COL.demandes).find({ passagerId: id }).sort({ date: -1 }).limit(MAX).toArray(),
    d.collection(COL.trajets).find({ conducteurId: id }).sort({ dateHeure: -1 }).limit(MAX).toArray(),
  ]);

  // Passager : le trajet (et son conducteur) de chaque demande.
  const idsTrajets = [...new Set(demandes.map((x) => x.trajetId))];
  const trajetsDemandes = await d.collection(COL.trajets).find({ _id: { $in: idsTrajets.map(_id) } }).toArray();
  const trajetDe = new Map((await avecConducteur(trajetsDemandes)).map((t) => [t.id, t]));
  const passager = demandes
    .filter((x) => trajetDe.has(x.trajetId)) // trajet supprimé : demande ignorée
    .map(({ _id: i, ...x }) => ({
      ...x, id: String(i), date: new Date(x.date).toISOString(), passagerNom: "", trajet: trajetDe.get(x.trajetId),
    }));

  // Conducteur : les passagers acceptés de chacun de ses trajets.
  const acceptees = await d.collection(COL.demandes)
    .find({ trajetId: { $in: mesTrajets.map((t) => String(t._id)) }, statut: "ACCEPTEE" }).toArray();
  const users = await d.collection(COL.utilisateurs)
    .find({ _id: { $in: [...new Set(acceptees.map((x) => x.passagerId))] as never[] } }).toArray();
  const nom = new Map(users.map((u: any) => [u._id, `${u.prenom ?? ""} ${u.nom ?? ""}`.trim()]));
  const passagersDe = new Map<string, { id: string; nom: string; modePaiement: string }[]>();
  for (const x of acceptees) {
    const liste = passagersDe.get(x.trajetId) ?? [];
    liste.push({ id: x.passagerId, nom: nom.get(x.passagerId) ?? "", modePaiement: x.modePaiement });
    passagersDe.set(x.trajetId, liste);
  }
  const conducteur = (await avecConducteur(mesTrajets))
    .map((t) => ({ ...t, passagers: passagersDe.get(t.id) ?? [] }));

  return { passager, conducteur };
});
