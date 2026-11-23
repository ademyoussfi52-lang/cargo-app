// MongoDB LOCAL pour développer sans Atlas (données gardées dans functions/.mongo-data).
//   npm run mongo-local      (laisser ce terminal ouvert)
// Lien : mongodb://127.0.0.1:27017  (déjà mis dans functions/.secret.local par scripts/setup.ps1)
import { mkdirSync } from "node:fs";
import { join } from "node:path";
import { MongoMemoryServer } from "mongodb-memory-server";

async function main() {
  const dbPath = join(__dirname, "..", ".mongo-data");
  mkdirSync(dbPath, { recursive: true });
  const srv = await MongoMemoryServer.create({ instance: { port: 27017, ip: "127.0.0.1", dbPath, storageEngine: "wiredTiger" } });
  console.log(`MongoDB local prêt : ${srv.getUri()}  (Ctrl+C pour arrêter)`);
  const stop = async () => { await srv.stop({ doCleanup: false }); process.exit(0); };
  process.on("SIGINT", stop);
  process.on("SIGTERM", stop);
}
main().catch((e) => { console.error(e); process.exit(1); });
