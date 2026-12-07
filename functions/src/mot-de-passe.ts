// Responsable : Dev A (Adem) — mot de passe oublié.
//
// 1. demanderNouveauMotDePasse : retrouve l'e-mail du compte (par numéro ou e-mail) et envoie le lien.
//    - Si un compte Gmail est configuré (SMTP_UTILISATEUR + SMTP_MOT_DE_PASSE, fichier functions/.env.local
//      jamais commité) : le serveur envoie lui-même un e-mail CarGo (marche aussi en local, avec les émulateurs).
//    - Sinon : Firebase envoie son propre e-mail (production ; l'émulateur n'envoie rien).
// 2. pageNouveauMotDePasse : page ouverte par le lien de l'e-mail CarGo, pour choisir le nouveau mot de passe.
import { lookup } from "node:dns/promises";
import { join } from "node:path";
import { getAuth, UserRecord } from "firebase-admin/auth";
import { HttpsError, onCall, onRequest } from "firebase-functions/v2/https";
import { createTransport } from "nodemailer";
import { opts } from "./db";
import { apiAuth, compteDuTelephone, emailInterne, estEmail, huitChiffres, masquer } from "./users";

/** Adresse de la page « Nouveau mot de passe ». En local : l'émulateur Functions (modifiable pour un téléphone en Wi-Fi). */
function urlPage(): string {
  if (process.env.URL_PAGE_MOT_DE_PASSE) return process.env.URL_PAGE_MOT_DE_PASSE;
  const projet = process.env.GCLOUD_PROJECT ?? "demo-cargo";
  return process.env.FUNCTIONS_EMULATOR === "true"
    ? `http://127.0.0.1:5001/${projet}/europe-west1/pageNouveauMotDePasse`
    : `https://europe-west1-${projet}.cloudfunctions.net/pageNouveauMotDePasse`;
}

const gmailConfigure = () => !!(process.env.SMTP_UTILISATEUR && process.env.SMTP_MOT_DE_PASSE);

/** Adresses fictives (test smoke, comptes de démo) : jamais d'envoi par Gmail, l'e-mail reviendrait en erreur. */
const adresseFictive = (email: string) => /@(exemple\.tn|cargo-demo\.tn)$/.test(email);

/** Envoie l'e-mail CarGo par Gmail (mot de passe d'application Google, pas le mot de passe du compte). */
async function envoyerParGmail(email: string, lien: string): Promise<void> {
  // Adresse trouvée par le système (comme le navigateur) : nodemailer interroge sinon lui-même
  // les serveurs DNS, ce qui échoue quand le PC utilise un DNS local (127.0.0.1).
  const { address } = await lookup("smtp.gmail.com", { family: 4 });
  const transport = createTransport({
    host: address,
    port: 465,
    secure: true,
    tls: { servername: "smtp.gmail.com" },
    connectionTimeout: 10_000,
    greetingTimeout: 10_000,
    auth: { user: process.env.SMTP_UTILISATEUR, pass: process.env.SMTP_MOT_DE_PASSE },
  });
  await transport.sendMail({ from: `CarGo <${process.env.SMTP_UTILISATEUR}>`, ...messageMotDePasse(email, lien) });
}

/** Logo CarGo (« C en virage »), joint à l'e-mail et affiché par son identifiant cid:logo-cargo. */
const LOGO = join(__dirname, "..", "assets", "logo-cargo.png");

/** Contenu de l'e-mail « mot de passe oublié » (sans l'expéditeur), avec le logo CarGo en en-tête. */
export function messageMotDePasse(email: string, lien: string) {
  return {
    to: email,
    subject: "CarGo — choisissez un nouveau mot de passe",
    text: `Bonjour,\n\nPour choisir un nouveau mot de passe CarGo, ouvrez ce lien :\n${lien}\n\n` +
      "Si vous n'avez rien demandé, ignorez cet e-mail : votre mot de passe ne change pas.\n\nL'équipe CarGo",
    html: `<div style="font-family:Arial,sans-serif;max-width:480px;margin:auto;padding:24px;color:#14171a">
      <table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 20px"><tr>
        <td style="padding-right:12px"><img src="cid:logo-cargo" width="48" height="48" alt="CarGo" style="display:block;border-radius:12px"></td>
        <td style="font-size:28px;font-weight:bold">Car<span style="color:#1fb862">Go</span></td></tr></table>
      <p style="font-size:16px;line-height:1.5">Bonjour,</p>
      <p style="font-size:16px;line-height:1.5">Vous avez demandé à changer votre mot de passe CarGo.</p>
      <p style="margin:28px 0"><a href="${lien}" style="background:#2fe07a;color:#062312;padding:14px 24px;border-radius:14px;
        text-decoration:none;font-weight:bold;font-size:16px">Choisir un nouveau mot de passe</a></p>
      <p style="font-size:14px;line-height:1.5;color:#6b7580">Si vous n'avez rien demandé, ignorez cet e-mail :
        votre mot de passe ne change pas.</p></div>`,
    attachments: [{ filename: "logo-cargo.png", path: LOGO, cid: "logo-cargo", contentType: "image/png" }],
  };
}

/** Mot de passe oublié : envoie le lien à l'e-mail du compte (trouvé par numéro ou e-mail). */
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
  const email = compte.email!;

  if (gmailConfigure() && !adresseFictive(email)) {
    const lienFirebase = new URL(await getAuth().generatePasswordResetLink(email));
    const code = lienFirebase.searchParams.get("oobCode");
    try {
      await envoyerParGmail(email, `${urlPage()}?oobCode=${encodeURIComponent(code ?? "")}`);
    } catch (e) {
      console.error("Envoi Gmail impossible", e);
      throw new HttpsError("internal", "ENVOI_IMPOSSIBLE");
    }
  } else {
    const r = await apiAuth("accounts:sendOobCode", { requestType: "PASSWORD_RESET", email });
    if (!r.ok) throw new HttpsError("internal", "ENVOI_IMPOSSIBLE");
  }
  return { email: masquer(email) };
});

// ---------- Page « Nouveau mot de passe » (HTML simple aux couleurs de l'app)

const echapper = (s: string) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

function page(contenu: string): string {
  return `<!doctype html><html lang="fr"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><title>CarGo · Nouveau mot de passe</title>
<style>
body{margin:0;background:#070707;color:#eef3f0;font:16px/1.5 system-ui,Segoe UI,Roboto,sans-serif;display:flex;justify-content:center}
main{width:100%;max-width:420px;padding:40px 24px}
.logo{font-size:40px;font-weight:900;letter-spacing:-.02em;margin:0 0 24px}.logo b{color:#2fe07a}
h1{font-size:26px;margin:0 0 8px}p{color:#c4ced5;margin:0 0 24px}
label{display:block;font-size:12px;letter-spacing:.12em;text-transform:uppercase;color:#7f8b95;margin:0 0 6px}
input{width:100%;box-sizing:border-box;background:#1a2028;border:1px solid #2a3038;border-radius:18px;color:#eef3f0;
font-size:17px;padding:16px 18px;margin:0 0 16px}input:focus{outline:none;border-color:#2fe07a}
button{width:100%;border:0;border-radius:18px;background:#2fe07a;color:#062312;font-size:17px;font-weight:700;padding:17px;margin-top:8px}
.erreur{background:#3a1818;color:#ff8a8a;border-radius:14px;padding:12px 14px;margin:0 0 18px}
.ok{font-size:48px;margin:0 0 8px}
</style></head><body><main><div class="logo">Car<b>Go</b></div>${contenu}</main></body></html>`;
}

function formulaire(code: string, erreur = ""): string {
  return page(`<h1>Nouveau mot de passe</h1><p>Choisissez le mot de passe de votre compte CarGo.</p>
${erreur ? `<div class="erreur">${echapper(erreur)}</div>` : ""}
<form method="post"><input type="hidden" name="oobCode" value="${echapper(code)}">
<label for="motDePasse">Nouveau mot de passe</label>
<input id="motDePasse" name="motDePasse" type="password" minlength="6" required autocomplete="new-password" placeholder="6 caractères minimum">
<label for="confirmation">Confirmer le mot de passe</label>
<input id="confirmation" name="confirmation" type="password" minlength="6" required autocomplete="new-password">
<button type="submit">Enregistrer</button></form>`);
}

/** Lien de l'e-mail CarGo : formulaire (GET), puis changement du mot de passe (POST). */
export const pageNouveauMotDePasse = onRequest({ region: "europe-west1" }, async (req, res) => {
  res.set("Content-Type", "text/html; charset=utf-8");
  const code = String(req.method === "POST" ? req.body?.oobCode ?? "" : req.query.oobCode ?? "");
  if (!code) {
    res.status(400).send(page("<h1>Lien invalide</h1><p>Redemandez un lien depuis l'application CarGo.</p>"));
    return;
  }
  if (req.method !== "POST") {
    res.send(formulaire(code));
    return;
  }
  const motDePasse = String(req.body?.motDePasse ?? "");
  if (motDePasse.length < 6) {
    res.send(formulaire(code, "6 caractères minimum."));
    return;
  }
  if (motDePasse !== String(req.body?.confirmation ?? "")) {
    res.send(formulaire(code, "Les mots de passe ne correspondent pas."));
    return;
  }
  const r = await apiAuth("accounts:resetPassword", { oobCode: code, newPassword: motDePasse });
  if (!r.ok) {
    res.status(400).send(page(`<h1>Lien expiré</h1><p>Ce lien n'est plus valable (déjà utilisé ou trop ancien).
Redemandez un lien depuis l'application CarGo.</p>`));
    return;
  }
  res.send(page(`<div class="ok">✓</div><h1>Mot de passe modifié</h1>
<p>Retournez dans l'application CarGo et connectez-vous avec votre nouveau mot de passe.</p>`));
});
