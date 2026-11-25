// Test de bout en bout des fonctions sur les émulateurs (Auth + Functions) :
//   terminal 1 : npm run mongo-local
//   terminal 2 : npm run emulateurs
//   terminal 3 : npm run smoke
const PROJET = "demo-cargo";
const AUTH = "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1";
const FN = `http://127.0.0.1:5001/${PROJET}/europe-west1`;

async function compte(email: string): Promise<string> {
  const body = JSON.stringify({ email, password: "motdepasse123", returnSecureToken: true });
  const h = { "Content-Type": "application/json" };
  let r = await fetch(`${AUTH}/accounts:signUp?key=demo`, { method: "POST", headers: h, body });
  if (!r.ok) r = await fetch(`${AUTH}/accounts:signInWithPassword?key=demo`, { method: "POST", headers: h, body });
  return (await r.json()).idToken;
}

async function appel(jeton: string, nom: string, data: unknown = {}) {
  const r = await fetch(`${FN}/${nom}`, {
    method: "POST",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${jeton}` },
    body: JSON.stringify({ data }),
  });
  const j = await r.json();
  if (j.error) throw new Error(`${nom} : ${j.error.status} ${j.error.message}`);
  return j.result;
}

async function main() {
  const conducteur = await compte(`conducteur.${Date.now()}@test.tn`);
  const passager = await compte(`passager.${Date.now()}@test.tn`);
  await appel(conducteur, "creerProfil", { nom: "Test", prenom: "Conducteur", telephone: "20111111" });
  await appel(passager, "creerProfil", { nom: "Test", prenom: "Passager", telephone: "20222222" });

  const depart = { adresse: "Tunis centre", latitude: 36.8, longitude: 10.18 };
  const arrivee = { adresse: "SUP'COM", latitude: 36.8919, longitude: 10.1878 };
  const trajet = { depart, arrivee, dateHeure: new Date(Date.now() + 7200_000).toISOString(), places: 2, prix: 3.5 };
  try { await appel(conducteur, "publierTrajet", trajet); throw new Error("aurait dû demander la vérification"); }
  catch (e) { if (!String(e).includes("VERIFICATION_REQUISE")) throw e; console.log("✓ 1re publication → VERIFICATION_REQUISE"); }

  await appel(conducteur, "soumettreDocuments", { documents: { cinRecto: "a", cinVerso: "b", permisRecto: "c", permisVerso: "d" } });
  const { id: trajetId } = await appel(conducteur, "publierTrajet", trajet);
  console.log("✓ trajet publié", trajetId);

  const offres = await appel(passager, "listerOffres");
  console.log(`✓ listerOffres : ${offres.length} offre(s)`);
  const proches = await appel(passager, "rechercherTrajets", { depart, arrivee });
  if (!proches.some((t: any) => t.id === trajetId)) throw new Error("rechercherTrajets ne trouve pas le trajet");
  console.log(`✓ rechercherTrajets : ${proches.length} trajet(s) proche(s)`);

  const { id: demandeId } = await appel(passager, "creerDemande", { trajetId, modePaiement: "ESPECES" });
  const recues = await appel(conducteur, "demandesRecues");
  console.log(`✓ demande créée, conducteur en voit ${recues.length}`);
  await appel(conducteur, "accepterDemande", { demandeId });
  console.log("✓ demande acceptée");
  await appel(passager, "creerAvis", { trajetId, note: 5, commentaire: "Parfait" });
  const profil = await appel(conducteur, "monProfil");
  console.log(`✓ avis créé — note conducteur : ${profil.noteMoyenne} (${profil.nbAvis} avis)`);

  // Profil public du conducteur, vu par le passager (écran « Profil conducteur »)
  const pub = await appel(passager, "profilPublic", { id: profil.id });
  if (pub.nbTrajets !== 1) throw new Error(`profilPublic.nbTrajets = ${pub.nbTrajets}, attendu 1`);
  if (pub.avis.length !== 1 || pub.avis[0].note !== 5 || pub.avis[0].auteur !== "Passager T.") {
    throw new Error(`profilPublic.avis inattendu : ${JSON.stringify(pub.avis)}`);
  }
  if ("telephone" in pub) throw new Error("profilPublic ne doit pas exposer le téléphone");
  // Sans id : son propre profil
  const moi = await appel(conducteur, "profilPublic");
  if (moi.id !== profil.id) throw new Error("profilPublic sans id doit renvoyer son propre profil");
  console.log(`✓ profilPublic : ${pub.nbTrajets} trajet, avis de « ${pub.avis[0].auteur} »`);
  console.log("\nTOUT FONCTIONNE ✅");
}
main().catch((e) => { console.error("ÉCHEC ❌", e.message ?? e); process.exit(1); });
