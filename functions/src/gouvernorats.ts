// Responsable : Dev B (Mouhamed Ali)
// Gouvernorat (Ariana, Monastir…) et délégation (Sakiet Ezzit, Menzel Chaker…) d'un point,
// à partir des contours officiels simplifiés. Sert à la recherche « Pour mon trajet » :
// - SUP'COM → Monastir trouve aussi Ghazala → Sahline (gouvernorats Ariana → Monastir) ;
// - Sakiet Ezzit → Menzel Chaker, dans le même gouvernorat, compare les délégations
//   (sinon tous les trajets à l'intérieur de Sfax sortiraient).
import { DELEGATIONS } from "./delegations-donnees";
import { GOUVERNORATS } from "./gouvernorats-donnees";

type Point = { latitude: number; longitude: number };
type Zone = { nom: string; polygones: number[][][][]; ouest: number; est: number; sud: number; nord: number };

// Cadre de chaque zone, calculé une fois : la plupart des tests s'arrêtent là.
function zone(nom: string, polygones: number[][][][]): Zone {
  const tous = polygones.flat(2);
  const lng = tous.map((p) => p[0]);
  const lat = tous.map((p) => p[1]);
  return { nom, polygones, ouest: Math.min(...lng), est: Math.max(...lng), sud: Math.min(...lat), nord: Math.max(...lat) };
}
const gouvernorats: Zone[] = GOUVERNORATS.map(([nom, polygones]) => zone(nom, polygones));
// Délégations rangées par gouvernorat : on ne teste que celles du bon gouvernorat.
const delegations = new Map<string, Zone[]>();
for (const [gouvernorat, cle, polygones] of DELEGATIONS) {
  delegations.set(gouvernorat, [...(delegations.get(gouvernorat) ?? []), zone(cle, polygones)]);
}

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
 * Zone qui contient le point, sinon la plus proche à moins de [marge] degrés
 * (contours simplifiés : un point de la côte ou d'une frontière peut tomber juste à côté).
 */
function zoneDe(lng: number, lat: number, zones: Zone[], marge: number): string | null {
  for (const z of zones) {
    if (lng < z.ouest || lng > z.est || lat < z.sud || lat > z.nord) continue;
    if (z.polygones.some((poly) => dansPolygone(lng, lat, poly))) return z.nom;
  }
  let proche: { nom: string; d: number } | null = null;
  for (const z of zones) {
    if (lng < z.ouest - marge || lng > z.est + marge || lat < z.sud - marge || lat > z.nord + marge) continue;
    const d = distanceAuBord(lng, lat, z);
    if (d <= marge && (!proche || d < proche.d)) proche = { nom: z.nom, d };
  }
  return proche?.nom ?? null;
}

/** Nom du gouvernorat qui contient le point (ex. « Ariana »), ou `null` hors de Tunisie. */
export function gouvernoratDe(p: Point): string | null {
  return zoneDe(p.longitude, p.latitude, gouvernorats, MARGE_DEGRES);
}

/**
 * Délégation qui contient le point, sous la forme « Gouvernorat / nom » (ex. « Sfax / ساقية الزيت ») :
 * les noms viennent d'OpenStreetMap et certains existent dans deux gouvernorats.
 * `null` hors de Tunisie. Toujours une délégation du gouvernorat renvoyé par [gouvernoratDe].
 */
export function delegationDe(p: Point): string | null {
  const gouvernorat = gouvernoratDe(p);
  if (!gouvernorat) return null;
  const zones = delegations.get(gouvernorat) ?? [];
  // Pas de délégation trouvée de près (contours simplifiés) : la plus proche du gouvernorat.
  return zoneDe(p.longitude, p.latitude, zones, MARGE_DEGRES) ?? zoneDe(p.longitude, p.latitude, zones, 1);
}
