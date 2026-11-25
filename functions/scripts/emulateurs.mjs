// Lance les émulateurs Firebase (Auth + Functions + Storage) pour le projet demo-cargo.
// L'émulateur Storage demande Java 21+ : on utilise celui d'Android Studio s'il le faut.
// Sans Java 21+, on démarre quand même Auth + Functions (sans Storage).
//   npm run emulateurs
import { spawn, spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import { join } from "node:path";

/** Version majeure de Java (« java -version » écrit sur stderr), 0 si absent. */
function majeure(java) {
  const r = spawnSync(java, ["-version"], { encoding: "utf8" });
  const m = `${r.stderr ?? ""}${r.stdout ?? ""}`.match(/version "(\d+)(?:\.(\d+))?/);
  if (!m) return 0;
  return m[1] === "1" ? Number(m[2]) : Number(m[1]); // « 1.8 » → 8
}

const env = { ...process.env };
const candidats = [
  env.JAVA_HOME,
  "C:\\Program Files\\Android\\Android Studio\\jbr",
  join(env.LOCALAPPDATA ?? "", "Programs", "Android Studio", "jbr"),
  "/Applications/Android Studio.app/Contents/jbr/Contents/Home",
  "/opt/android-studio/jbr",
].filter(Boolean);

let javaOk = majeure("java") >= 21;
if (!javaOk) {
  for (const home of candidats) {
    const java = join(home, "bin", process.platform === "win32" ? "java.exe" : "java");
    if (existsSync(java) && majeure(java) >= 21) {
      env.JAVA_HOME = home;
      // Sous Windows la variable s'appelle « Path » : on garde son vrai nom.
      const cle = Object.keys(env).find((k) => k.toUpperCase() === "PATH") ?? "PATH";
      env[cle] = `${join(home, "bin")}${process.platform === "win32" ? ";" : ":"}${env[cle] ?? ""}`;
      javaOk = true;
      console.log(`Java 21+ trouvé : ${home}`);
      break;
    }
  }
}
const seulement = javaOk ? "auth,functions,storage" : "auth,functions";
if (!javaOk) console.warn("⚠ Java 21+ introuvable : émulateur Storage désactivé (envoi des photos impossible en local).");

const p = spawn("firebase", ["emulators:start", "--project", "demo-cargo", "--only", seulement], {
  env,
  stdio: "inherit",
  shell: process.platform === "win32",
});
p.on("exit", (code) => process.exit(code ?? 0));
