// Crée les index MongoDB (à lancer une fois par base) :
//   $env:MONGODB_URI="<lien>"; npm run indexes
import { MongoClient } from "mongodb";

async function main() {
  const uri = process.env.MONGODB_URI;
  if (!uri) throw new Error("Définir la variable d'environnement MONGODB_URI.");
  const client = await new MongoClient(uri).connect();
  const db = client.db("cargo");
  await db.collection("trajets").createIndexes([
    { key: { departGeo: "2dsphere" } },
    { key: { arriveeGeo: "2dsphere" } },
    { key: { statut: 1, dateHeure: 1 } },
    { key: { conducteurId: 1 } },
  ]);
  await db.collection("demandes").createIndexes([
    { key: { conducteurId: 1, date: -1 } },
    { key: { trajetId: 1, passagerId: 1 } },
  ]);
  await db.collection("avis").createIndex({ trajetId: 1, passagerId: 1 }, { unique: true });
  await db.collection("notifications").createIndex({ utilisateurId: 1, date: -1 });
  await db.collection("documentsVerification").createIndex({ conducteurId: 1 });
  console.log("Index créés.");
  await client.close();
}
main().catch((e) => { console.error(e); process.exit(1); });
