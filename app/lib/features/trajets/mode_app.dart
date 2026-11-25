// Responsable : Dev B (Mouhamed Ali)
// Mode choisi sur l'Accueil : « Chercher » (passager) ou « Publier » (conducteur).
// Partagé avec la barre du bas (onglets différents) et le Profil (infos conducteur ou non).
import 'package:flutter/foundation.dart';

enum ModeAccueil { chercher, publier }

/// Mode de toute l'application. Les écrans l'écoutent avec `ValueListenableBuilder`.
final modeApp = ValueNotifier<ModeAccueil>(ModeAccueil.chercher);
