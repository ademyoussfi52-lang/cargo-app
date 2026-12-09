// Test de bout en bout des fonctions sur les émulateurs (Auth + Functions) :
//   terminal 1 : npm run mongo-local
//   terminal 2 : npm run emulateurs
//   terminal 3 : npm run smoke
import { createTransport } from "nodemailer";
import { messageMotDePasse } from "../src/mot-de-passe";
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

  // Publications refusées : chaque règle renvoie son code (traduit par l'appli).
  const dans = (heures: number) => new Date(Date.now() + heures * 3600_000).toISOString();
  const refusees: [string, Record<string, unknown>][] = [
    ["DATE_PASSEE", { dateHeure: dans(-1) }],
    ["DATE_TROP_LOINTAINE", { dateHeure: dans(24 * 70) }],
    ["DATE_INVALIDE", { dateHeure: "demain" }],
    ["PLACES_INVALIDES", { places: 0 }],
    ["PLACES_INVALIDES", { places: 9 }],
    ["PLACES_INVALIDES", { places: 2.5 }],
    ["PRIX_INVALIDE", { prix: -1 }],
    ["PRIX_INVALIDE", { prix: 1000 }],
    ["PRIX_INVALIDE", { prix: "3" }],
    ["LIEU_INVALIDE", { depart: { adresse: "", latitude: 36.8, longitude: 10.18 } }],
    ["LIEU_INVALIDE", { arrivee: { adresse: "Nulle part", latitude: 200, longitude: 10 } }],
    ["LIEUX_TROP_PROCHES", { arrivee: { ...depart, adresse: "Tunis centre bis" } }],
  ];
  for (const [code, changement] of refusees) {
    try {
      await appel(conducteur, "publierTrajet", { ...trajet, ...changement });
      throw new Error(`publierTrajet aurait dû refuser (${code}) : ${JSON.stringify(changement)}`);
    } catch (e) {
      if (!String(e).includes(`INVALID_ARGUMENT ${code}`)) throw e;
    }
  }
  console.log(`✓ publierTrajet refuse les données invalides (${refusees.length} cas)`);

  const { id: trajetId } = await appel(conducteur, "publierTrajet", trajet);
  console.log("✓ trajet publié", trajetId);

  const offres = await appel(passager, "listerOffres");
  console.log(`✓ listerOffres : ${offres.length} offre(s)`);
  const proches = await appel(passager, "rechercherTrajets", { depart, arrivee });
  if (!proches.some((t: any) => t.id === trajetId)) throw new Error("rechercherTrajets ne trouve pas le trajet");
  console.log(`✓ rechercherTrajets : ${proches.length} trajet(s) proche(s)`);

  const { id: demandeId } = await appel(passager, "creerDemande", { trajetId, modePaiement: "ESPECES" });
  const recues = await appel(conducteur, "demandesRecues");
  const recue = recues.find((x: any) => x.id === demandeId);
  if (recue?.trajet?.id !== trajetId || !recue.trajet.conducteurNom) {
    throw new Error(`demandesRecues sans son trajet : ${JSON.stringify(recue)}`);
  }
  console.log(`✓ demande créée, conducteur en voit ${recues.length} (avec leur trajet)`);
  await appel(conducteur, "accepterDemande", { demandeId });
  console.log("✓ demande acceptée");
  const aNoter = await appel(passager, "trajetParId", { id: trajetId });
  if (aNoter.id !== trajetId || !aNoter.conducteurNom) throw new Error("trajetParId : trajet incomplet");
  console.log("✓ trajetParId (écran « Notez votre trajet »)");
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
  // Historique (menu ☰) : le passager voit sa demande acceptée ET celle refusée,
  // le conducteur voit ses trajets avec les passagers acceptés.
  const { id: trajetRefuse } = await appel(conducteur, "publierTrajet", { ...trajet, dateHeure: dans(5) });
  const { id: demandeRefusee } = await appel(passager, "creerDemande", { trajetId: trajetRefuse, modePaiement: "CARTE" });
  await appel(conducteur, "refuserDemande", { demandeId: demandeRefusee });
  const histPassager = await appel(passager, "monHistorique");
  const statutDe = (id: string) => histPassager.passager.find((x: any) => x.id === id)?.statut;
  if (statutDe(demandeId) !== "ACCEPTEE" || statutDe(demandeRefusee) !== "REFUSEE") {
    throw new Error(`monHistorique (passager) inattendu : ${JSON.stringify(histPassager.passager)}`);
  }
  if (!histPassager.passager.every((x: any) => x.trajet?.conducteurNom && x.trajet?.depart?.adresse)) {
    throw new Error("monHistorique (passager) : trajet incomplet");
  }
  if (histPassager.conducteur.length !== 0) throw new Error("monHistorique : le passager n'a publié aucun trajet");
  const histConducteur = await appel(conducteur, "monHistorique");
  const conduit = histConducteur.conducteur.find((t: any) => t.id === trajetId);
  if (conduit?.passagers?.length !== 1 || conduit.passagers[0].nom !== "Passager Test") {
    throw new Error(`monHistorique (conducteur) sans son passager : ${JSON.stringify(conduit)}`);
  }
  if (histConducteur.conducteur.find((t: any) => t.id === trajetRefuse)?.passagers?.length !== 0) {
    throw new Error("monHistorique (conducteur) : un passager refusé ne doit pas apparaître");
  }
  console.log(`✓ monHistorique : passager ${histPassager.passager.length} demande(s) dont 1 refusée, conducteur ${histConducteur.conducteur.length} trajet(s)`);

  // Recherche par gouvernorat : Ghazala → Sahline est trouvé depuis SUP'COM → Monastir (Ariana → Monastir),
  // mais pas depuis Tunis centre → Monastir (gouvernorat de Tunis).
  const ghazala = { adresse: "Cité El Ghazala", latitude: 36.895, longitude: 10.183 };
  const sahline = { adresse: "Sahline", latitude: 35.7517, longitude: 10.7116 };
  const monastir = { adresse: "Monastir", latitude: 35.7643, longitude: 10.8113 };
  const { id: versMonastir } = await appel(conducteur, "publierTrajet", { ...trajet, depart: ghazala, arrivee: sahline });
  const memeGouvernorat = await appel(passager, "rechercherTrajets", { depart: arrivee, arrivee: monastir });
  if (!memeGouvernorat.some((t: any) => t.id === versMonastir)) throw new Error("recherche par gouvernorat : Ghazala → Sahline introuvable");
  const autreGouvernorat = await appel(passager, "rechercherTrajets", { depart, arrivee: monastir });
  if (autreGouvernorat.some((t: any) => t.id === versMonastir)) throw new Error("recherche par gouvernorat : trouvé depuis Tunis");
  console.log("✓ rechercherTrajets par gouvernorat (SUP'COM → Monastir trouve Ghazala → Sahline)");

  // Dans un seul gouvernorat, on compare les délégations : Sakiet Ezzit → Menzel Chaker trouve
  // un autre trajet entre ces deux délégations, mais pas Sfax centre → Agareb (aussi dans Sfax).
  const sakiet = { adresse: "Sakiet Ezzit", latitude: 34.8, longitude: 10.76 };
  const sakietNord = { adresse: "Sakiet Ezzit, route de Tunis", latitude: 34.815, longitude: 10.745 };
  const menzelChaker = { adresse: "Menzel Chaker", latitude: 34.96, longitude: 10.37 };
  const sfaxCentre = { adresse: "Sfax centre", latitude: 34.7406, longitude: 10.7603 };
  const agareb = { adresse: "Agareb", latitude: 34.74, longitude: 10.53 };
  const { id: memeDelegation } = await appel(conducteur, "publierTrajet", { ...trajet, depart: sakietNord, arrivee: menzelChaker });
  const { id: autreDelegation } = await appel(conducteur, "publierTrajet", { ...trajet, depart: sfaxCentre, arrivee: agareb });
  const dansSfax = await appel(passager, "rechercherTrajets", { depart: sakiet, arrivee: menzelChaker });
  if (!dansSfax.some((t: any) => t.id === memeDelegation)) throw new Error("recherche par délégation : Sakiet Ezzit → Menzel Chaker introuvable");
  if (dansSfax.some((t: any) => t.id === autreDelegation)) throw new Error("recherche par délégation : Sfax centre → Agareb ne doit pas sortir");
  console.log("✓ rechercherTrajets par délégation (dans Sfax : Sakiet Ezzit → Menzel Chaker seulement)");

  await motDePasseOublie();
  await suppressionDeCompte();
  await emailAvecLogo();
  console.log("\nTOUT FONCTIONNE ✅");
}

/** Appel d'une fonction sans être connecté ; renvoie le résultat ou le message d'erreur. */
async function appelPublic(nom: string, data: unknown) {
  const r = await fetch(`${FN}/${nom}`, {
    method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ data }),
  });
  const j = await r.json();
  return j.error ? { erreur: String(j.error.message) } : { resultat: j.result };
}

/** Inscription avec e-mail, connexion par numéro, mot de passe oublié (lien Firebase). */
async function motDePasseOublie() {
  const tel = `2${String(Date.now()).slice(-7)}`;
  const email = `test.${Date.now()}@exemple.tn`;
  const inscrit = await appelPublic("inscription", { prenom: "Test", nom: "Oubli", telephone: tel, email, motDePasse: "ancien123" });
  if (inscrit.erreur) throw new Error(`inscription : ${inscrit.erreur}`);
  const doublon = await appelPublic("inscription", { prenom: "X", nom: "Y", telephone: tel, email: `autre.${email}`, motDePasse: "ancien123" });
  if (doublon.erreur !== "TELEPHONE_DEJA_UTILISE") throw new Error(`doublon de numéro accepté : ${JSON.stringify(doublon)}`);
  console.log("✓ inscription avec e-mail (numéro déjà utilisé refusé)");

  const seConnecter = async (motDePasse: string) => {
    const c = await appelPublic("connexionTelephone", { telephone: tel, motDePasse });
    if (c.erreur) return c.erreur;
    const r = await fetch(`${AUTH}/accounts:signInWithCustomToken?key=demo`, {
      method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ token: c.resultat.jeton, returnSecureToken: true }),
    });
    const { idToken } = await r.json();
    return (await appel(idToken, "monProfil")).email as string;
  };
  if ((await seConnecter("ancien123")) !== email) throw new Error("connexionTelephone ne connecte pas le bon compte");
  if ((await seConnecter("mauvais")) !== "IDENTIFIANTS_INCORRECTS") throw new Error("mauvais mot de passe accepté");
  console.log("✓ connexion par numéro (mauvais mot de passe refusé)");

  const parNumero = await appelPublic("demanderNouveauMotDePasse", { identifiant: tel });
  const parEmail = await appelPublic("demanderNouveauMotDePasse", { identifiant: email.toUpperCase() });
  if (parNumero.resultat?.email !== "t•••@exemple.tn" || parEmail.resultat?.email !== "t•••@exemple.tn") {
    throw new Error(`demanderNouveauMotDePasse : ${JSON.stringify([parNumero, parEmail])}`);
  }
  const inconnu = await appelPublic("demanderNouveauMotDePasse", { identifiant: "inconnu@exemple.tn" });
  if (inconnu.erreur !== "COMPTE_INTROUVABLE") throw new Error(`compte inconnu : ${JSON.stringify(inconnu)}`);

  // Le lien envoyé par Firebase contient un code : l'émulateur Auth le montre ici.
  const codes = (await (await fetch(`http://127.0.0.1:9099/emulator/v1/projects/${PROJET}/oobCodes`)).json()).oobCodes as any[];
  const lien = codes.filter((c) => c.email === email && c.requestType === "PASSWORD_RESET").pop();
  if (!lien) throw new Error("aucun lien de réinitialisation envoyé");
  console.log("✓ lien « nouveau mot de passe » envoyé (par numéro et par e-mail ; compte inconnu refusé)");

  // Page « Nouveau mot de passe » ouverte par le lien de l'e-mail.
  const page = `${FN}/pageNouveauMotDePasse?oobCode=${encodeURIComponent(lien.oobCode)}`;
  const formulaire = await fetch(page);
  if (!formulaire.ok || !(await formulaire.text()).includes('name="motDePasse"')) throw new Error("page sans formulaire");
  const envoi = (champs: Record<string, string>) => fetch(page, {
    method: "POST", headers: { "Content-Type": "application/x-www-form-urlencoded" }, body: new URLSearchParams(champs),
  }).then((r) => r.text());
  if (!(await envoi({ oobCode: lien.oobCode, motDePasse: "nouveau123", confirmation: "autre123" })).includes("ne correspondent pas")) {
    throw new Error("la page accepte deux mots de passe différents");
  }
  if (!(await envoi({ oobCode: lien.oobCode, motDePasse: "nouveau123", confirmation: "nouveau123" })).includes("Mot de passe modifié")) {
    throw new Error("la page n'a pas changé le mot de passe");
  }
  if ((await seConnecter("nouveau123")) !== email) throw new Error("le nouveau mot de passe ne marche pas");
  if ((await seConnecter("ancien123")) !== "IDENTIFIANTS_INCORRECTS") throw new Error("l'ancien mot de passe marche encore");
  console.log("✓ nouveau mot de passe choisi via le lien, l'ancien ne marche plus");
}
/**
 * Paramètres › Supprimer le compte : il faut le mot de passe ; le compte, le profil et les demandes
 * disparaissent (la place réservée est rendue), les trajets du conducteur aussi, le numéro redevient libre.
 */
async function suppressionDeCompte() {
  const suffixe = String(Date.now()).slice(-6);
  const inscrire = async (prenom: string, tel: string) => {
    const email = `${prenom.toLowerCase()}.${suffixe}@exemple.tn`;
    const r = await appelPublic("inscription", { prenom, nom: "Suppression", telephone: tel, email, motDePasse: "secret123" });
    if (r.erreur) throw new Error(`inscription : ${r.erreur}`);
    const c = await fetch(`${AUTH}/accounts:signInWithPassword?key=demo`, {
      method: "POST", headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password: "secret123", returnSecureToken: true }),
    });
    return (await c.json()).idToken as string;
  };
  const telConducteur = `3${suffixe}1`.padEnd(8, "0");
  const telPassager = `5${suffixe}2`.padEnd(8, "0");
  const conducteur = await inscrire("Conducteur", telConducteur);
  const passager = await inscrire("Passager", telPassager);
  await appel(conducteur, "soumettreDocuments", { documents: { cinRecto: "a", cinVerso: "b", permisRecto: "c", permisVerso: "d" } });
  const trajet = {
    depart: { adresse: "Tunis centre", latitude: 36.8, longitude: 10.18 },
    arrivee: { adresse: "SUP'COM", latitude: 36.8919, longitude: 10.1878 },
    dateHeure: new Date(Date.now() + 3 * 3600_000).toISOString(), places: 3, prix: 2,
  };
  const { id: trajetId } = await appel(conducteur, "publierTrajet", trajet);
  const { id: demandeId } = await appel(passager, "creerDemande", { trajetId, modePaiement: "ESPECES" });
  await appel(conducteur, "accepterDemande", { demandeId });
  if ((await appel(conducteur, "trajetParId", { id: trajetId })).placesLibres !== 2) throw new Error("place non réservée");

  // Mauvais mot de passe : rien n'est supprimé.
  try {
    await appel(passager, "supprimerCompte", { motDePasse: "mauvais" });
    throw new Error("supprimerCompte accepte un mauvais mot de passe");
  } catch (e) {
    if (!String(e).includes("MOT_DE_PASSE_INCORRECT")) throw e;
  }
  await appel(passager, "monProfil");
  console.log("✓ supprimerCompte refuse un mauvais mot de passe");

  // Le passager supprime son compte : sa demande disparaît et sa place est rendue au conducteur.
  await appel(passager, "supprimerCompte", { motDePasse: "secret123" });
  const connexion = await appelPublic("connexionTelephone", { telephone: telPassager, motDePasse: "secret123" });
  if (connexion.erreur !== "IDENTIFIANTS_INCORRECTS") throw new Error("le compte supprimé peut encore se connecter");
  if ((await appel(conducteur, "demandesRecues")).some((x: any) => x.id === demandeId)) {
    throw new Error("la demande du compte supprimé est restée");
  }
  if ((await appel(conducteur, "trajetParId", { id: trajetId })).placesLibres !== 3) {
    throw new Error("la place du passager supprimé n'a pas été rendue");
  }
  const reinscrit = await appelPublic("inscription", {
    prenom: "Passager", nom: "Suppression", telephone: telPassager, email: `nouveau.${suffixe}@exemple.tn`, motDePasse: "secret123",
  });
  if (reinscrit.erreur) throw new Error(`le numéro du compte supprimé n'est pas libéré : ${reinscrit.erreur}`);
  console.log("✓ supprimerCompte (passager) : compte, profil et demande effacés, place rendue, numéro libéré");

  // Le conducteur supprime son compte : ses trajets disparaissent des offres.
  await appel(conducteur, "supprimerCompte", { motDePasse: "secret123" });
  if ((await appel(await compte(`temoin.${suffixe}@test.tn`), "listerOffres")).some((t: any) => t.id === trajetId)) {
    throw new Error("le trajet du conducteur supprimé est encore proposé");
  }
  console.log("✓ supprimerCompte (conducteur) : ses trajets sont retirés");
}

main().catch((e) => { console.error("ÉCHEC ❌", e.message ?? e); process.exit(1); });

/** L'e-mail « mot de passe oublié » contient le logo CarGo en image jointe (construit, pas envoyé). */
async function emailAvecLogo() {
  const message = messageMotDePasse("test@exemple.tn", "http://lien.test/page?oobCode=abc");
  const { message: brut } = await createTransport({ streamTransport: true, buffer: true }).sendMail({ from: "CarGo <test@exemple.tn>", ...message });
  const texte = brut.toString();
  if (!message.html.includes('src="cid:logo-cargo"')) throw new Error("l'e-mail n'affiche pas le logo");
  if (!/Content-ID: <logo-cargo>/i.test(texte) || !texte.includes("Content-Type: image/png")) throw new Error("le logo n'est pas joint à l'e-mail");
  if (!message.text.includes("http://lien.test/page?oobCode=abc")) throw new Error("le lien manque dans l'e-mail");
  console.log("✓ e-mail « mot de passe oublié » avec le logo CarGo joint");
}
