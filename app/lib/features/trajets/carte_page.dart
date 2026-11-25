// Responsable : Dev B (Mouhamed Ali)
// Écran : Carte — toucher la carte pour poser le repère (vert = départ, bleu = arrivée), puis valider.
// Renvoie le Lieu choisi à l'écran appelant :
//   final lieu = await context.push<Lieu>(Routes.carte);                  // départ
//   final lieu = await context.push<Lieu>('${Routes.carte}?pour=arrivee'); // arrivée
// Étape 1 : l'adresse est la position (latitude, longitude).
// Étape 3 : adresse réelle (géocodage inverse) + position GPS de l'utilisateur.
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../models/lieu.dart';

const _centreTunis = LatLng(36.8400, 10.2000);

class CartePage extends StatefulWidget {
  const CartePage({super.key, this.pourArrivee, this.afficherTuiles = true});

  /// Repère d'arrivée (bleu) ou de départ (vert).
  /// Si `null`, lu dans l'adresse de la page : `?pour=arrivee`.
  final bool? pourArrivee;

  /// `false` dans les tests : pas de tuiles OpenStreetMap à télécharger.
  final bool afficherTuiles;

  @override
  State<CartePage> createState() => _CartePageState();
}

class _CartePageState extends State<CartePage> {
  LatLng? _point;

  bool get _arrivee =>
      widget.pourArrivee ??
      GoRouterState.of(context).uri.queryParameters['pour'] == 'arrivee';

  void _valider() {
    final p = _point;
    if (p == null) return;
    context.pop(
      Lieu(
        adresse: adresseDuPoint(p),
        latitude: p.latitude,
        longitude: p.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final couleur = _arrivee ? CargoColors.blue : CargoColors.go;
    final point = _point;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: FlutterMap(
              key: const Key('carte'),
              options: MapOptions(
                initialCenter: _centreTunis,
                initialZoom: 12,
                onTap: (_, p) => setState(() => _point = p),
              ),
              children: [
                if (widget.afficherTuiles)
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'tn.supcom.cargo.cargo',
                  ),
                if (point != null)
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: point,
                        width: 44,
                        height: 44,
                        alignment: Alignment.topCenter,
                        child: Icon(
                          Icons.location_on,
                          color: couleur,
                          size: 44,
                        ),
                      ),
                    ],
                  ),
                if (widget.afficherTuiles)
                  const SimpleAttributionWidget(source: Text('OpenStreetMap')),
              ],
            ),
          ),
          // En-tête : retour + titre.
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Retour',
                    onPressed: () => context.pop(),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: CargoColors.bg,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: CargoColors.line),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: couleur, size: 12),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _arrivee
                                  ? "Choisir l'arrivée"
                                  : 'Choisir le départ',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: CargoTheme.display(16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Bas : position choisie + validation.
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              decoration: const BoxDecoration(
                color: CargoColors.bg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 24)],
              ),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      point == null
                          ? 'Touchez la carte pour placer le repère.'
                          : adresseDuPoint(point),
                      key: const Key('position-choisie'),
                      style: TextStyle(
                        fontSize: 16,
                        color: point == null
                            ? CargoColors.muted
                            : CargoColors.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CargoButton(
                      label: 'Valider ce point',
                      onPressed: point == null ? null : _valider,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Texte affiché pour un point (étape 1, en attendant le géocodage inverse).
String adresseDuPoint(LatLng p) =>
    'Point sur la carte (${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)})';
