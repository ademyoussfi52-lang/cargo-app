// Crée les index MongoDB (à lancer une fois par base, et après une mise à jour du serveur) :
//   $env:MONGODB_URI="<lien>"; npm run indexes
// Complète aussi les trajets publiés avant l'ajout des gouvernorats / délégations (recherche par zone).
import { MongoClient } from "mongodb";
import { delegationDe, gouvernoratDe } from "../src/gouvernorats";

async function main() {
  const uri = process.env.MONGODB_URI;
  if (!uri) throw new Error("Définir la variable d'environnement MONGODB_URI.");
  const client = await new MongoClient(uri).connect();
  const db = client.db("cargo");
  await db.collection("trajets").createIndexes([
    { key: { departGeo: "2dsphere" } },
    { key: { arriveeGeo: "2dsphere" } },
    { key: { statut: 1, dateHeure: 1 } },
    { key: { departGouvernorat: 1, arriveeGouvernorat: 1, dateHeure: 1 } },
    { key: { departDelegation: 1, arriveeDelegation: 1, dateHeure: 1 } },
    { key: { conducteurId: 1 } },
  ]);
  // Trajets sans délégations (publiés avant leur ajout) : on calcule les zones depuis les coordonnées.
  let completes = 0;
  for await (const t of db.collection<any>("trajets").find({ departDelegation: { $exists: false } })) {
    await db.collection<any>("trajets").updateOne({ _id: t._id }, {
      $set: {
        departGouvernorat: gouvernoratDe(t.depart), arriveeGouvernorat: gouvernoratDe(t.arrivee),
        departDelegation: delegationDe(t.depart), arriveeDelegation: delegationDe(t.arrivee),
      },
    });
    completes++;
  }
  if (completes) console.log(`${completes} trajet(s) complété(s) avec leurs gouvernorats et délégations.`);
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
