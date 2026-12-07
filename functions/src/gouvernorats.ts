// Responsable : Dev B (Mouhamed Ali)
// Gouvernorat d'un point (Ariana, Tunis, Monastir…), à partir des contours officiels simplifiés.
// Sert à la recherche « Pour mon trajet » : SUP'COM → Monastir trouve aussi Ghazala → Sahline,
// car les deux trajets vont du gouvernorat d'Ariana à celui de Monastir.
import { GOUVERNORATS } from "./gouvernorats-donnees";

type Point = { latitude: number; longitude: number };
type Zone = { nom: string; polygones: number[][][][]; ouest: number; est: number; sud: number; nord: number };

// Cadre de chaque gouvernorat, calculé une fois : la plupart des tests s'arrêtent là.
const zones: Zone[] = GOUVERNORATS.map(([nom, polygones]) => {
  const tous = polygones.flat(2);
  const lng = tous.map((p) => p[0]);
  const lat = tous.map((p) => p[1]);
  return { nom, polygones, ouest: Math.min(...lng), est: Math.max(...lng), sud: Math.min(...lat), nord: Math.max(...lat) };
});

/** Le point est-il dans l'anneau ? (lancer de rayon ; anneau = [[lng, lat], …]) */
function dansAnneau(lng: number, lat: number, anneau: number[][]): boolean {
  let dedans = false;
  for (let i = 0, j = anneau.length - 1; i < anneau.length; j = i++) {
    const [xi, yi] = anneau[i];
    const [xj, yj] = anneau[j];
    if (yi > lat !== yj > lat && lng < ((xj - xi) * (lat - yi)) / (yj - yi) + xi) dedans = !dedans;
  }
  return dedans;
}

/** Dans le polygone : dans le contour extérieur et hors de ses trous. */
const dansPolygone = (lng: number, lat: number, [exterieur, ...trous]: number[][][]) =>
  dansAnneau(lng, lat, exterieur) && !trous.some((t) => dansAnneau(lng, lat, t));

/** Distance approximative (en degrés) d'un point au bord le plus proche d'une zone. */
function distanceAuBord(lng: number, lat: number, zone: Zone): number {
  let min = Infinity;
  for (const polygone of zone.polygones) {
    for (const anneau of polygone) {
      for (let i = 0, j = anneau.length - 1; i < anneau.length; j = i++) {
        const [ax, ay] = anneau[j];
        const [bx, by] = anneau[i];
        const dx = bx - ax, dy = by - ay;
        const t = dx || dy ? Math.max(0, Math.min(1, ((lng - ax) * dx + (lat - ay) * dy) / (dx * dx + dy * dy))) : 0;
        min = Math.min(min, Math.hypot(lng - (ax + t * dx), lat - (ay + t * dy)));
      }
    }
  }
  return min;
}

/** Marge pour les points juste hors des contours simplifiés (côte, port, île) : ~2 km. */
const MARGE_DEGRES = 0.02;

/**
 * Nom du gouvernorat qui contient le point, ou `null` hors de Tunisie.
 * Un point tout près de la côte ou d'une frontière (contours simplifiés) est rattaché
 * au gouvernorat le plus proche, à moins de ~2 km.
 */
export function gouvernoratDe(p: Point): string | null {
  const { latitude: lat, longitude: lng } = p;
  for (const z of zones) {
    if (lng < z.ouest || lng > z.est || lat < z.sud || lat > z.nord) continue;
    if (z.polygones.some((poly) => dansPolygone(lng, lat, poly))) return z.nom;
  }
  let proche: { nom: string; d: number } | null = null;
  for (const z of zones) {
    if (lng < z.ouest - MARGE_DEGRES || lng > z.est + MARGE_DEGRES
      || lat < z.sud - MARGE_DEGRES || lat > z.nord + MARGE_DEGRES) continue;
    const d = distanceAuBord(lng, lat, z);
    if (d <= MARGE_DEGRES && (!proche || d < proche.d)) proche = { nom: z.nom, d };
  }
  return proche?.nom ?? null;
}
