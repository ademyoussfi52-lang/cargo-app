// Responsable : Dev C (Hedi & Youssef) — notifications (historique MongoDB + push FCM).
import { getMessaging } from "firebase-admin/messaging";
import { COL, db } from "./db";

export async function notifier(utilisateurId: string, titre: string, message: string): Promise<void> {
  const d = await db();
  await d.collection(COL.notifications).insertOne({ utilisateurId, titre, message, date: new Date(), lue: false });
  const u: any = await d.collection(COL.utilisateurs).findOne({ _id: utilisateurId as never });
  if (u?.fcmToken) {
    // TODO(Dev C): enregistrer fcmToken côté app (firebase_messaging) dans le profil.
    await getMessaging().send({ token: u.fcmToken, notification: { title: titre, body: message } }).catch(() => undefined);
  }
}
