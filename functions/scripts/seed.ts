// Données de démonstration : conducteurs, passagers, trajets à venir sur 7 jours et avis.
//   $env:MONGODB_URI="<lien>"; npm run seed
// À relancer quelques heures avant une démo : les trajets sont calculés à partir de maintenant.
//
// Avant d'insérer, supprime :
// - les données marquées { demo: true } (une exécution précédente) ;
// - les comptes créés par `npm run smoke` (« Test Conducteur », « Test Passager », « Test Oubli »)
//   avec leurs trajets, demandes, avis, documents et notifications.
// Les vrais comptes et leurs trajets ne sont jamais touchés.
import { MongoClient } from "mongodb";
import { delegationDe, gouvernoratDe } from "../src/gouvernorats";

type Lieu = { adresse: string; latitude: number; longitude: number };
const lieux = {
  supcom: { adresse: "SUP'COM, Ariana", latitude: 36.8919, longitude: 10.1878 },
  ariana: { adresse: "Ariana Centre", latitude: 36.8625, longitude: 10.1956 },
  ghazala: { adresse: "Cité El Ghazala, Ariana", latitude: 36.8950, longitude: 10.1830 },
  centre: { adresse: "Avenue Habib Bourguiba, Tunis", latitude: 36.7999, longitude: 10.1800 },
  lac: { adresse: "Les Berges du Lac 2, Tunis", latitude: 36.8441, longitude: 10.2752 },
  marsa: { adresse: "La Marsa", latitude: 36.8782, longitude: 10.3247 },
  manar: { adresse: "El Manar, Tunis", latitude: 36.8380, longitude: 10.1520 },
  benArous: { adresse: "Ben Arous", latitude: 36.7531, longitude: 10.2189 },
  manouba: { adresse: "La Manouba", latitude: 36.8100, longitude: 10.0970 },
  sousse: { adresse: "Sousse, Gare routière", latitude: 35.8256, longitude: 10.6370 },
  sfax: { adresse: "Sfax Centre", latitude: 34.7406, longitude: 10.7603 },
  bizerte: { adresse: "Bizerte Centre", latitude: 37.2744, longitude: 9.8739 },
  nabeul: { adresse: "Nabeul", latitude: 36.4561, longitude: 10.7376 },
  hammamet: { adresse: "Hammamet", latitude: 36.4000, longitude: 10.6167 },
  monastir: { adresse: "Monastir, El Medina", latitude: 35.7643, longitude: 10.8113 },
  sahline: { adresse: "Sahline, Monastir", latitude: 35.7517, longitude: 10.7116 },
  aeroportMonastir: { adresse: "Aéroport Monastir Habib-Bourguiba", latitude: 35.7581, longitude: 10.7547 },
  kairouan: { adresse: "Kairouan", latitude: 35.6781, longitude: 10.0963 },
  sakietEzzit: { adresse: "Sakiet Ezzit, Sfax", latitude: 34.8000, longitude: 10.7600 },
  sakietEzzitNord: { adresse: "Route de Tunis km 9, Sakiet Ezzit", latitude: 34.8150, longitude: 10.7450 },
  menzelChaker: { adresse: "Menzel Chaker, Sfax", latitude: 34.9600, longitude: 10.3700 },
  sakietEddaier: { adresse: "Sakiet Eddaier, Sfax", latitude: 34.7900, longitude: 10.8000 },
  agareb: { adresse: "Agareb, Sfax", latitude: 34.7400, longitude: 10.5300 },
} satisfies Record<string, Lieu>;
const geo = (l: Lieu) => ({ type: "Point", coordinates: [l.longitude, l.latitude] });

// Conducteurs (identité vérifiée) et passagers (auteurs des avis).
const conducteurs = [
  ["demo-sami", "Sami", "Ben Ali"], ["demo-ines", "Inès", "Trabelsi"], ["demo-karim", "Karim", "Jaziri"],
  ["demo-amira", "Amira", "Gharbi"], ["demo-youssef", "Youssef", "Haddad"], ["demo-salma", "Salma", "Ayari"],
  ["demo-mehdi", "Mehdi", "Bouaziz"], ["demo-rania", "Rania", "Mansouri"],
] as const;
const passagers = [
  ["demo-p-aziz", "Aziz", "Kefi"], ["demo-p-nour", "Nour", "Hamdi"], ["demo-p-omar", "Omar", "Chaabane"],
  ["demo-p-lina", "Lina", "Mejri"], ["demo-p-fares", "Farès", "Sassi"],
] as const;
type IdConducteur = (typeof conducteurs)[number][0];

/** Date à `jours` jours d'ici, à hh:mm (heure du PC). Déjà passée aujourd'hui → demain. */
function le(jours: number, heure: number, minute = 0): Date {
  const d = new Date();
  d.setDate(d.getDate() + jours);
  d.setHours(heure, minute, 0, 0);
  if (jours >= 0 && d.getTime() <= Date.now() + 30 * 60_000) d.setDate(d.getDate() + 1);
  return d;
}

// Trajets à venir : [conducteur, départ, arrivée, jour, heure, minute, places, prix].
// Tunis → Sousse revient 4 fois : « Pour mon trajet » montre une vraie liste triée par note.
const aVenir: [IdConducteur, Lieu, Lieu, number, number, number, number, number][] = [
  ["demo-sami", lieux.centre, lieux.supcom, 0, 7, 30, 3, 3.5],
  ["demo-ines", lieux.lac, lieux.supcom, 0, 8, 0, 2, 4],
  ["demo-karim", lieux.centre, lieux.supcom, 1, 7, 45, 1, 3],
  ["demo-amira", lieux.manar, lieux.supcom, 1, 8, 15, 3, 2.5],
  ["demo-sami", lieux.supcom, lieux.marsa, 0, 18, 0, 3, 4.5],
  ["demo-salma", lieux.ariana, lieux.lac, 1, 17, 30, 2, 4],
  ["demo-ines", lieux.manouba, lieux.centre, 2, 8, 0, 4, 2.5],
  ["demo-mehdi", lieux.benArous, lieux.lac, 2, 7, 30, 3, 3],
  ["demo-youssef", lieux.centre, lieux.sousse, 1, 9, 0, 3, 15],
  ["demo-rania", lieux.centre, lieux.sousse, 1, 14, 30, 2, 14],
  ["demo-mehdi", lieux.centre, lieux.sousse, 2, 7, 0, 4, 13],
  ["demo-amira", lieux.centre, lieux.sousse, 3, 17, 0, 1, 16],
  ["demo-youssef", lieux.sousse, lieux.centre, 3, 18, 30, 3, 15],
  ["demo-salma", lieux.centre, lieux.sfax, 2, 6, 30, 3, 25],
  ["demo-karim", lieux.sfax, lieux.centre, 5, 16, 0, 2, 25],
  ["demo-rania", lieux.supcom, lieux.bizerte, 4, 17, 0, 3, 8],
  ["demo-sami", lieux.centre, lieux.nabeul, 5, 9, 30, 3, 9],
  ["demo-ines", lieux.lac, lieux.hammamet, 6, 10, 0, 2, 10],
  ["demo-youssef", lieux.centre, lieux.monastir, 4, 8, 0, 3, 17],
  ["demo-mehdi", lieux.centre, lieux.kairouan, 6, 9, 0, 2, 14],
  // Gouvernorat d'Ariana → gouvernorat de Monastir, par des lieux différents :
  // « SUP'COM → Monastir » les trouve tous les trois (recherche par gouvernorat).
  ["demo-amira", lieux.ariana, lieux.monastir, 2, 8, 30, 3, 18],
  ["demo-rania", lieux.ghazala, lieux.aeroportMonastir, 3, 6, 0, 2, 17],
  ["demo-salma", lieux.ariana, lieux.sahline, 4, 15, 0, 3, 16],
  // À l'intérieur de Sfax : « Sakiet Ezzit → Menzel Chaker » trouve les deux premiers, le retour
  // les deux suivants (mêmes délégations), pas les deux derniers (autres délégations de Sfax).
  ["demo-karim", lieux.sakietEzzit, lieux.menzelChaker, 1, 7, 0, 3, 4],
  ["demo-salma", lieux.sakietEzzitNord, lieux.menzelChaker, 3, 16, 30, 2, 4.5],
  // Retours Menzel Chaker → Sakiet Ezzit (un trajet ne compte que dans son sens).
  ["demo-karim", lieux.menzelChaker, lieux.sakietEzzit, 1, 18, 0, 3, 4],
  ["demo-mehdi", lieux.menzelChaker, lieux.sakietEzzitNord, 3, 18, 15, 2, 4.5],
  ["demo-karim", lieux.sfax, lieux.agareb, 2, 8, 0, 3, 3],
  ["demo-mehdi", lieux.sakietEddaier, lieux.sfax, 1, 7, 30, 2, 2],
];

// Trajets déjà faits, avec leur avis : [conducteur, départ, arrivée, il y a N jours, passager, note, commentaire].
// La note moyenne de chaque conducteur est calculée à partir de ces avis (profil cohérent avec l'offre).
const passes: [IdConducteur, Lieu, Lieu, number, string, number, string][] = [
  ["demo-sami", lieux.centre, lieux.supcom, 3, "demo-p-aziz", 5, "Très ponctuel, conduite tranquille."],
  ["demo-sami", lieux.centre, lieux.supcom, 6, "demo-p-nour", 5, "Super trajet, je recommande !"],
  ["demo-sami", lieux.supcom, lieux.marsa, 9, "demo-p-omar", 4, "Bonne ambiance, un peu de retard."],
  ["demo-ines", lieux.lac, lieux.supcom, 2, "demo-p-lina", 5, "Voiture propre et climatisée."],
  ["demo-ines", lieux.manouba, lieux.centre, 8, "demo-p-fares", 4, "Sympa, rien à redire."],
  ["demo-karim", lieux.centre, lieux.supcom, 4, "demo-p-omar", 4, "Correct."],
  ["demo-karim", lieux.sfax, lieux.centre, 12, "demo-p-aziz", 3, "Départ avec 20 minutes de retard."],
  ["demo-amira", lieux.manar, lieux.supcom, 5, "demo-p-nour", 5, "Très agréable, merci Amira !"],
  ["demo-youssef", lieux.centre, lieux.sousse, 7, "demo-p-lina", 5, "Trajet rapide, très bonne conduite."],
  ["demo-youssef", lieux.sousse, lieux.centre, 10, "demo-p-fares", 5, "Parfait du début à la fin."],
  ["demo-youssef", lieux.centre, lieux.monastir, 15, "demo-p-aziz", 4, "Bien, pause café en route."],
  ["demo-salma", lieux.centre, lieux.sfax, 6, "demo-p-omar", 5, "Ponctuelle et prudente."],
  ["demo-mehdi", lieux.centre, lieux.sousse, 4, "demo-p-nour", 4, "Bon conducteur."],
  ["demo-mehdi", lieux.benArous, lieux.lac, 9, "demo-p-lina", 3, "Musique un peu forte."],
  ["demo-rania", lieux.supcom, lieux.bizerte, 11, "demo-p-fares", 5, "Très sympa et à l'heure."],
];

async function main() {
  const uri = process.env.MONGODB_URI;
  if (!uri) throw new Error("Définir la variable d'environnement MONGODB_URI.");
  const client = await new MongoClient(uri).connect();
  const db = client.db("cargo");
  const users = db.collection<any>("utilisateurs");
  const trajets = db.collection<any>("trajets");
  const demandes = db.collection<any>("demandes");
  const avis = db.collection<any>("avis");

  // 1. Nettoyage : comptes du test « smoke » et leurs données.
  const comptesTest = await users.find({
    $or: [
      { nom: "Test", prenom: { $in: ["Conducteur", "Passager"] } },
      { prenom: "Test", nom: "Oubli" },
    ],
  }, { projection: { _id: 1 } }).toArray();
  const idsTest = comptesTest.map((u) => u._id);
  const trajetsTest = (await trajets.find({ conducteurId: { $in: idsTest } }, { projection: { _id: 1 } }).toArray())
    .map((t) => String(t._id));
  await demandes.deleteMany({ $or: [{ passagerId: { $in: idsTest } }, { conducteurId: { $in: idsTest } }] });
  await avis.deleteMany({ $or: [{ passagerId: { $in: idsTest } }, { trajetId: { $in: trajetsTest } }] });
  await trajets.deleteMany({ conducteurId: { $in: idsTest } });
  await db.collection<any>("documentsVerification").deleteMany({ conducteurId: { $in: idsTest } });
  await db.collection<any>("notifications").deleteMany({ utilisateurId: { $in: idsTest } });
  await users.deleteMany({ _id: { $in: idsTest } });

  // 2. Nettoyage : démo précédente.
  const trajetsDemo = (await trajets.find({ demo: true }, { projection: { _id: 1 } }).toArray()).map((t) => String(t._id));
  await avis.deleteMany({ $or: [{ demo: true }, { trajetId: { $in: trajetsDemo } }] });
  await demandes.deleteMany({ $or: [{ demo: true }, { trajetId: { $in: trajetsDemo } }] });
  await trajets.deleteMany({ demo: true });
  await users.deleteMany({ demo: true });

  // 3. Utilisateurs : note et nombre d'avis calculés à partir des avis ci-dessous.
  const notes = new Map<string, number[]>();
  for (const [c, , , , , note] of passes) notes.set(c, [...(notes.get(c) ?? []), note]);
  const ilYa = (jours: number) => new Date(Date.now() - jours * 86_400_000);
  const telephone = (i: number) => `2900${String(i).padStart(4, "0")}`;
  await users.insertMany([
    ...conducteurs.map(([_id, prenom, nom], i) => {
      const n = notes.get(_id) ?? [];
      const moyenne = n.length ? Math.round((n.reduce((a, b) => a + b, 0) / n.length) * 10) / 10 : 0;
      return { _id, prenom, nom, telephone: telephone(i + 1), estVerifie: true,
        noteMoyenne: moyenne, nbAvis: n.length, creeLe: ilYa(60 + i * 20), demo: true };
    }),
    ...passagers.map(([_id, prenom, nom], i) => ({
      _id, prenom, nom, telephone: telephone(i + 101), estVerifie: false,
      noteMoyenne: 0, nbAvis: 0, creeLe: ilYa(30 + i * 10), demo: true,
    })),
  ]);

  // 4. Trajets à venir.
  const trajet = (conducteurId: string, depart: Lieu, arrivee: Lieu, dateHeure: Date, places: number, prix: number, statut: string) => ({
    conducteurId, depart, arrivee, departGeo: geo(depart), arriveeGeo: geo(arrivee),
    departGouvernorat: gouvernoratDe(depart), arriveeGouvernorat: gouvernoratDe(arrivee),
    departDelegation: delegationDe(depart), arriveeDelegation: delegationDe(arrivee),
    dateHeure, placesLibres: places, prixParPlace: prix, statut, creeLe: new Date(), demo: true,
  });
  await trajets.insertMany(aVenir.map(([c, d, a, jour, h, m, places, prix]) =>
    trajet(c, d, a, le(jour, h, m), places, prix, "PUBLIE")));

  // 5. Trajets passés, la demande acceptée du passager et son avis.
  for (const [c, d, a, jours, passagerId, note, commentaire] of passes) {
    const date = ilYa(jours);
    const r = await trajets.insertOne(trajet(c, d, a, date, 2, 5, "TERMINE"));
    const trajetId = String(r.insertedId);
    await demandes.insertOne({ trajetId, passagerId, conducteurId: c, date, statut: "ACCEPTEE",
      modePaiement: "ESPECES", demo: true });
    await avis.insertOne({ trajetId, passagerId, note, commentaire, date: new Date(date.getTime() + 3 * 3600_000), demo: true });
  }

  console.log(`Nettoyage : ${idsTest.length} compte(s) de test supprimé(s) avec leurs données.`);
  console.log(`Démo : ${conducteurs.length} conducteurs, ${passagers.length} passagers, `
    + `${aVenir.length} trajets à venir (7 jours), ${passes.length} trajets passés avec avis.`);
  await client.close();
}
main().catch((e) => { console.error(e); process.exit(1); });
