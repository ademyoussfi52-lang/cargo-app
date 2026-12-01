// Responsable : Dev A (Adem) — Auth, profil, vérification CIN + permis.
import { getAuth, UserRecord } from "firebase-admin/auth";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { COL, db, opts, uid } from "./db";

// ---------- Compte : inscription avec e-mail, connexion par numéro, mot de passe oublié
// Le compte Firebase Auth porte la vraie adresse e-mail : Firebase envoie lui-même (gratuitement)
// le lien « nouveau mot de passe ». Le numéro sert à retrouver le compte, côté serveur seulement :
// l'app ne reçoit jamais l'e-mail complet d'un autre compte.
// Les messages d'erreur sont des codes (TELEPHONE_DEJA_UTILISE…) traduits dans l'app.

/** API REST de Firebase Auth (émulateur en local). */
function urlAuth(methode: string): string {
  const emulateur = process.env.FIREBASE_AUTH_EMULATOR_HOST;
  const base = emulateur ? `http://${emulateur}/identitytoolkit.googleapis.com/v1` : "https://identitytoolkit.googleapis.com/v1";
  // Clé d'API Web du projet (publique). En production : CLE_API_WEB dans functions/.env.
  return `${base}/${methode}?key=${process.env.CLE_API_WEB ?? "cle-emulateur"}`;
}

async function apiAuth(methode: string, corps: object): Promise<{ ok: boolean; erreur: string }> {
  const r = await fetch(urlAuth(methode), {
    method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify(corps),
  });
  const j: any = await r.json().catch(() => ({}));
  return { ok: r.ok, erreur: String(j?.error?.message ?? "") };
}

/** Garde les 8 chiffres d'un numéro tunisien (même règle que l'app), sinon null. */
function huitChiffres(saisie: unknown): string | null {
  let c = String(saisie ?? "").replace(/\D/g, "");
  if (c.startsWith("00216")) c = c.slice(5);
  if (c.length === 11 && c.startsWith("216")) c = c.slice(3);
  return /^[2-9]\d{7}$/.test(c) ? c : null;
}

/** « 22345678 » → « +216 22 345 678 » (format enregistré dans le profil). */
const telAffiche = (t: string) => `+216 ${t.slice(0, 2)} ${t.slice(2, 5)} ${t.slice(5)}`;
const estEmail = (s: string) => /^[^@\s]+@[^@\s]+\.[^@\s]{2,}$/.test(s);
/** « adem.youssfi@gmail.com » → « a•••@gmail.com » */
const masquer = (email: string) => `${email.charAt(0)}•••@${email.split("@")[1]}`;
/** Anciens comptes : identifiant interne sans vraie boîte e-mail. */
const emailInterne = (email?: string) => !email || email.endsWith("@cargo.tn");

/**
 * Compte Firebase de ce numéro. Ignore les profils dont le compte n'existe plus
 * (en local, l'émulateur Auth oublie les comptes à chaque redémarrage, MongoDB non).
 */
async function compteDuTelephone(t: string): Promise<UserRecord | null> {
  const profils = await (await db()).collection(COL.utilisateurs).find({ telephone: telAffiche(t) }).toArray();
  for (const p of profils) {
    try {
      return await getAuth().getUser(String(p._id));
    } catch (e: any) {
      if (e?.code !== "auth/user-not-found") throw e;
    }
  }
  return null;
}

/** Crée le compte (e-mail + mot de passe) et le profil. Appelée sans être connecté. */
export const inscription = onCall(opts, async (req) => {
  const { prenom, nom, telephone, email, motDePasse } = req.data ?? {};
  if (!prenom || !nom || !telephone || !email || !motDePasse) {
    throw new HttpsError("invalid-argument", "prenom, nom, telephone, email et motDePasse requis.");
  }
  const t = huitChiffres(telephone);
  if (!t) throw new HttpsError("invalid-argument", "TELEPHONE_INVALIDE");
  const mail = String(email).trim().toLowerCase();
  if (!estEmail(mail)) throw new HttpsError("invalid-argument", "EMAIL_INVALIDE");
  if (String(motDePasse).length < 6) throw new HttpsError("invalid-argument", "MOT_DE_PASSE_FAIBLE");
  if (await compteDuTelephone(t)) throw new HttpsError("already-exists", "TELEPHONE_DEJA_UTILISE");

  let compte: UserRecord;
  try {
    compte = await getAuth().createUser({ email: mail, password: String(motDePasse), displayName: `${prenom} ${nom}` });
  } catch (e: any) {
    if (e?.code === "auth/email-already-exists") throw new HttpsError("already-exists", "EMAIL_DEJA_UTILISE");
    if (e?.code === "auth/invalid-email") throw new HttpsError("invalid-argument", "EMAIL_INVALIDE");
    if (e?.code === "auth/invalid-password") throw new HttpsError("invalid-argument", "MOT_DE_PASSE_FAIBLE");
    throw e;
  }
  const utilisateurs = (await db()).collection(COL.utilisateurs);
  // Profils orphelins de ce numéro (compte supprimé ou émulateur redémarré).
  await utilisateurs.deleteMany({ telephone: telAffiche(t), _id: { $ne: compte.uid as never } });
  await utilisateurs.updateOne(
    { _id: compte.uid as never },
    {
      $setOnInsert: { estVerifie: false, noteMoyenne: 0, nbAvis: 0, creeLe: new Date() },
      $set: { nom, prenom, telephone: telAffiche(t), email: mail },
    },
    { upsert: true },
  );
  return { ok: true };
});

/** Connexion par numéro : vérifie le mot de passe du compte de ce numéro, renvoie un jeton de connexion. */
export const connexionTelephone = onCall(opts, async (req) => {
  const t = huitChiffres(req.data?.telephone);
  const compte = t ? await compteDuTelephone(t) : null;
  if (!compte?.email) throw new HttpsError("unauthenticated", "IDENTIFIANTS_INCORRECTS");
  const r = await apiAuth("accounts:signInWithPassword", {
    email: compte.email, password: String(req.data?.motDePasse ?? ""), returnSecureToken: false,
  });
  if (!r.ok) {
    if (r.erreur.startsWith("TOO_MANY_ATTEMPTS")) throw new HttpsError("resource-exhausted", "TROP_DE_TENTATIVES");
    throw new HttpsError("unauthenticated", "IDENTIFIANTS_INCORRECTS");
  }
  return { jeton: await getAuth().createCustomToken(compte.uid) };
});

/** Mot de passe oublié : Firebase envoie le lien à l'e-mail du compte (trouvé par numéro ou e-mail). */
export const demanderNouveauMotDePasse = onCall(opts, async (req) => {
  const saisie = String(req.data?.identifiant ?? "").trim().toLowerCase();
  let compte: UserRecord | null = null;
  if (estEmail(saisie)) {
    compte = await getAuth().getUserByEmail(saisie).catch((e: any) => {
      if (e?.code === "auth/user-not-found") return null;
      throw e;
    });
  } else {
    const t = huitChiffres(saisie);
    if (t) compte = await compteDuTelephone(t);
  }
  if (!compte) throw new HttpsError("not-found", "COMPTE_INTROUVABLE");
  if (emailInterne(compte.email)) throw new HttpsError("failed-precondition", "AUCUN_EMAIL");
  const r = await apiAuth("accounts:sendOobCode", { requestType: "PASSWORD_RESET", email: compte.email });
  if (!r.ok) throw new HttpsError("internal", "ENVOI_IMPOSSIBLE");
  return { email: masquer(compte.email!) };
});

export const creerProfil = onCall(opts, async (req) => {
  const id = uid(req);
  const { nom, prenom, telephone } = req.data ?? {};
  if (!nom || !prenom || !telephone) throw new HttpsError("invalid-argument", "nom, prenom et telephone requis.");
  await (await db()).collection(COL.utilisateurs).updateOne(
    { _id: id as never },
    { $setOnInsert: { estVerifie: false, noteMoyenne: 0, nbAvis: 0, creeLe: new Date() }, $set: { nom, prenom, telephone } },
    { upsert: true },
  );
  return { ok: true };
});

export const monProfil = onCall(opts, async (req) => {
  const id = uid(req);
  const u = await (await db()).collection(COL.utilisateurs).findOne({ _id: id as never });
  if (!u) throw new HttpsError("not-found", "Profil introuvable.");
  return { ...u, id };
});

/** « Hedi Trigui » → « Hedi T. » (on n'affiche pas le nom complet des passagers). */
const nomCourt = (u: any) => (u ? `${u.prenom} ${String(u.nom ?? "").charAt(0).toUpperCase()}.`.trim() : "Passager");

/**
 * Profil visible par les autres (écrans « Profil » et « Profil conducteur ») :
 * jamais le téléphone. Sans `id` → son propre profil.
 */
export const profilPublic = onCall(opts, async (req) => {
  const moi = uid(req);
  const id: string = req.data?.id || moi;
  const d = await db();
  const u: any = await d.collection(COL.utilisateurs).findOne({ _id: id as never });
  if (!u) throw new HttpsError("not-found", "Profil introuvable.");

  const trajetIds = (await d.collection(COL.trajets).find({ conducteurId: id }, { projection: { _id: 1 } }).toArray())
    .map((t) => String(t._id));
  const avis = await d.collection(COL.avis).find({ trajetId: { $in: trajetIds } }).sort({ date: -1 }).limit(20).toArray();
  const auteurs = await d.collection(COL.utilisateurs)
    .find({ _id: { $in: avis.map((a) => a.passagerId) as never[] } }).toArray();
  const parId = new Map(auteurs.map((a: any) => [a._id, a]));

  return {
    id,
    nom: u.nom,
    prenom: u.prenom,
    estVerifie: !!u.estVerifie,
    noteMoyenne: u.noteMoyenne ?? 0,
    nbAvis: u.nbAvis ?? 0,
    nbTrajets: trajetIds.length,
    membreDepuis: (u.creeLe ? new Date(u.creeLe) : new Date()).toISOString(),
    avis: avis.map((a) => ({
      auteur: nomCourt(parId.get(a.passagerId)),
      note: a.note,
      commentaire: a.commentaire ?? "",
      date: new Date(a.date).toISOString(),
    })),
  };
});

/** 1re publication : enregistre les photos (chemins Firebase Storage) et marque le conducteur comme vérifié. */
export const soumettreDocuments = onCall(opts, async (req) => {
  const id = uid(req);
  const docs = (req.data?.documents ?? {}) as Record<string, string>;
  const requis = ["cinRecto", "cinVerso", "permisRecto", "permisVerso"];
  if (!requis.every((k) => typeof docs[k] === "string")) {
    throw new HttpsError("invalid-argument", `Documents requis : ${requis.join(", ")}.`);
  }
  const d = await db();
  await d.collection(COL.documents).insertMany([
    { conducteurId: id, type: "CIN", photoRecto: docs.cinRecto, photoVerso: docs.cinVerso, dateEnvoi: new Date() },
    { conducteurId: id, type: "PERMIS", photoRecto: docs.permisRecto, photoVerso: docs.permisVerso, dateEnvoi: new Date() },
  ]);
  // TODO(Dev A): vérification manuelle / automatique avant de passer estVerifie à true.
  await d.collection(COL.utilisateurs).updateOne({ _id: id as never }, { $set: { estVerifie: true } });
  return { ok: true };
});
