// Données de test (conducteurs + trajets autour de Tunis) :
//   $env:MONGODB_URI="<lien>"; npm run seed
// Supprime d'abord les données marquées { demo: true }.
import { MongoClient } from "mongodb";

const lieux = {
  supcom: { adresse: "SUP'COM, Ariana", latitude: 36.8919, longitude: 10.1878 },
  lac: { adresse: "Les Berges du Lac, Tunis", latitude: 36.8380, longitude: 10.2420 },
  centre: { adresse: "Avenue Habib Bourguiba, Tunis", latitude: 36.7999, longitude: 10.1800 },
  manouba: { adresse: "La Manouba", latitude: 36.8100, longitude: 10.0970 },
  marsa: { adresse: "La Marsa", latitude: 36.8782, longitude: 10.3247 },
};
const geo = (l: { latitude: number; longitude: number }) => ({ type: "Point", coordinates: [l.longitude, l.latitude] });

async function main() {
  const uri = process.env.MONGODB_URI;
  if (!uri) throw new Error("Définir la variable d'environnement MONGODB_URI.");
  const client = await new MongoClient(uri).connect();
  const db = client.db("cargo");
  const users = db.collection<any>("utilisateurs");
  const trajets = db.collection<any>("trajets");
  await users.deleteMany({ demo: true });
  await trajets.deleteMany({ demo: true });

  await users.insertMany([
    { _id: "demo-sami", nom: "Ben Ali", prenom: "Sami", telephone: "20000001", estVerifie: true, noteMoyenne: 4.8, nbAvis: 23, demo: true },
    { _id: "demo-ines", nom: "Trabelsi", prenom: "Inès", telephone: "20000002", estVerifie: true, noteMoyenne: 4.5, nbAvis: 11, demo: true },
    { _id: "demo-karim", nom: "Jaziri", prenom: "Karim", telephone: "20000003", estVerifie: true, noteMoyenne: 3.9, nbAvis: 6, demo: true },
  ]);
  const h = (heures: number) => new Date(Date.now() + heures * 3600_000);
  const t = (conducteurId: string, depart: any, arrivee: any, dans: number, places: number, prix: number) => ({
    conducteurId, depart, arrivee, departGeo: geo(depart), arriveeGeo: geo(arrivee),
    dateHeure: h(dans), placesLibres: places, prixParPlace: prix, statut: "PUBLIE", creeLe: new Date(), demo: true,
  });
  await trajets.insertMany([
    t("demo-sami", lieux.centre, lieux.supcom, 2, 3, 3.5),
    t("demo-ines", lieux.lac, lieux.supcom, 3, 2, 4),
    t("demo-karim", lieux.centre, lieux.supcom, 5, 1, 3),
    t("demo-sami", lieux.supcom, lieux.marsa, 8, 3, 4.5),
    t("demo-ines", lieux.manouba, lieux.centre, 24, 4, 2.5),
  ]);
  console.log("Données de test insérées (3 conducteurs, 5 trajets).");
  await client.close();
}
main().catch((e) => { console.error(e); process.exit(1); });
