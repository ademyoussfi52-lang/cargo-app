// Responsable : Dev B (Mouhamed Ali)
// Écran : Accueil — carte + fiche glissante « Chercher un trajet » / « Publier un trajet ».
// Départ / Arrivée : on écrit directement dans le champ (suggestions juste en dessous),
// ou on touche l'icône carte à droite du champ actif pour placer le repère à la main.
// « Chercher » transmet départ / arrivée aux Offres ; « Publier » envoie le trajet au serveur
// (serveur_trajets.dart).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/i18n/langue.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../models/lieu.dart';
import '../profil/garde_verification.dart';
import 'adresse.dart';
import 'carte_page.dart' show adresseDuPoint;
import 'credit_carte.dart';
import 'itineraire.dart';
import 'logo_accueil.dart';
import 'mode_app.dart';
import 'position.dart';
import 'recherche_lieu.dart';
import 'serveur_trajets.dart';
import '../../core/widgets/cargo_widgets.dart';
import '../../core/widgets/verre_liquide.dart';
import '../menu/menu_lateral.dart';

export 'mode_app.dart' show ModeAccueil, modeApp;

const _centreTunis = LatLng(36.8400, 10.2000);

/// Partage de la ligne « places | prix » en mode Publier : places un peu plus larges.
const flexPlaces = 11, flexPrix = 9;

/// Taille du logo CarGo en haut de l'Accueil (petit).
const tailleLogoAccueil = 22.0;

/// Icône des champs Départ / Arrivée (au repos) : le même repère que sur la carte,
/// vert pour le départ, bleu pour l'arrivée.
const iconeRepere = Icons.location_on;

// Hauteurs de la fiche (fraction de l'écran) : repos avant la 1re mesure du contenu,
// minimum, et dépliée pendant la saisie d'un lieu (aussi le maximum au repos).
const _ficheRepos = 0.58, _ficheMin = 0.25, _ficheSaisie = 0.92;

/// Marges de la fiche autour de son contenu : haut (12) et bas (20) de la liste,
/// espace sous le verre (12, sans la zone système), plus 2 px d'arrondi.
const _margesFiche = 12.0 + 20.0 + 12.0 + 2.0;
const _animation = Duration(milliseconds: 240);

class AccueilPage extends StatefulWidget {
  const AccueilPage({
    super.key,
    this.afficherCarte = true,
    this.verifierIdentite = exigerVerification,
    this.chargerItineraire = itineraireOsrm,
    this.chercherLieux = lieuxPhoton,
    this.publierTrajet = publicationServeur,
    this.localiser = positionGps,
    this.chercherAdresse = adresseNominatim,
    this.mode,
  });

  /// `false` dans les tests : pas de tuiles OpenStreetMap à télécharger.
  final bool afficherCarte;

  /// Garde « identité vérifiée » avant de publier (module profil, Dev A). Injectable pour les tests.
  final VerifierIdentite verifierIdentite;

  /// Calcul de la route réelle entre départ et arrivée. Injectable pour les tests.
  final ChargeurItineraire chargerItineraire;

  /// Recherche de lieux par leur nom pendant la frappe. Injectable pour les tests.
  final ChercheurLieux chercherLieux;

  /// Envoi du trajet au serveur. Injectable pour les tests.
  final PublieurTrajet publierTrajet;

  /// Position GPS du téléphone. Injectable pour les tests.
  final Localisateur localiser;

  /// Nom réel d'un point (pour « Ma position »). Injectable pour les tests.
  final ChercheurAdresse chercherAdresse;

  /// Chercher / Publier, partagé avec la barre du bas et le Profil (par défaut : [modeApp]).
  final ValueNotifier<ModeAccueil>? mode;

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final _carte = MapController();
  final _fiche = DraggableScrollableController();

  /// Fiche dépliée pour la saisie d'un lieu (place pour les suggestions).
  bool _ficheDepliee = false;

  /// Limite gardée pendant une descente animée (sinon la fiche sauterait).
  double? _maxPendantDescente;

  /// Numéro de la dernière animation de la fiche : une plus ancienne ne touche plus à rien.
  int _animationFiche = 0;

  /// Hauteur disponible pour la fiche (pour convertir des pixels en fraction d'écran).
  double _hauteurDispo = 0;

  /// Hauteur mesurée du contenu de la fiche, et zone système en bas de l'écran.
  double? _hauteurContenu;
  double _zoneSystemeBas = 0;
  final _prix = TextEditingController(text: '5');
  final _texteDepart = TextEditingController();
  final _texteArrivee = TextEditingController();
  final _focusDepart = FocusNode(debugLabel: 'depart');
  final _focusArrivee = FocusNode(debugLabel: 'arrivee');

  /// Texte tapé dans le champ actif, et lieux trouvés sur OpenStreetMap pour ce texte.
  String _requete = '';
  List<Lieu> _resultats = const [];
  bool _rechercheEnCours = false;
  Timer? _attenteFrappe;

  /// Numéro de la dernière recherche : une réponse plus ancienne est ignorée.
  int _demandeRecherche = 0;

  ValueNotifier<ModeAccueil> get _modePartage => widget.mode ?? modeApp;
  ModeAccueil get _mode => _modePartage.value;
  Lieu? _depart;
  Lieu? _arrivee;
  DateTime _dateHeure = _prochaineHeure();
  int _places = 3;

  /// Publication envoyée, réponse du serveur attendue (bouton bloqué).
  bool _publicationEnCours = false;

  /// Dernière position GPS connue (point bleu sur la carte), et recherche en cours.
  LatLng? _maPosition;
  bool _localisationEnCours = false;

  Itineraire? _itineraire;
  bool _calculItineraire = false;

  /// Numéro de la dernière demande : une réponse plus ancienne est ignorée.
  int _demandeItineraire = 0;

  static DateTime _prochaineHeure() {
    final n = DateTime.now().add(const Duration(hours: 1));
    return DateTime(n.year, n.month, n.day, n.hour);
  }

  @override
  void initState() {
    super.initState();
    _focusDepart.addListener(() => _focusChange(depart: true));
    _focusArrivee.addListener(() => _focusChange(depart: false));
    _modePartage.addListener(_modeChange);
    _localiserAuDemarrage();
  }

  /// Au démarrage : point bleu et carte centrée sur l'utilisateur, si la position est permise.
  /// Silencieux en cas d'échec : « Ma position » expliquera le problème si on la choisit.
  Future<void> _localiserAuDemarrage() async {
    try {
      final p = await widget.localiser();
      if (!mounted) return;
      setState(() => _maPosition = p);
      if (_depart == null && _arrivee == null && widget.afficherCarte) {
        _carte.move(p, 14);
      }
    } catch (_) {
      // Position refusée, GPS coupé, carte pas encore prête… : la carte reste sur Tunis.
    }
  }

  /// « Ma position » comme départ : position GPS puis nom réel du lieu.
  Future<void> _utiliserMaPosition() async {
    if (_localisationEnCours) return;
    setState(() => _localisationEnCours = true);
    try {
      final p = await widget.localiser();
      String? nom;
      try {
        nom = await widget.chercherAdresse(p);
      } catch (_) {
        nom = null;
      }
      if (!mounted) return;
      setState(() => _maPosition = p);
      _choisirLieu(
        Lieu(
          adresse: nom ?? adresseDuPoint(p),
          latitude: p.latitude,
          longitude: p.longitude,
        ),
        depart: true,
      );
    } on PositionIndisponible catch (e) {
      if (mounted) signalerProblemePosition(context, e.probleme);
    } finally {
      if (mounted) setState(() => _localisationEnCours = false);
    }
  }

  @override
  void didUpdateWidget(AccueilPage ancien) {
    super.didUpdateWidget(ancien);
    final avant = ancien.mode ?? modeApp;
    if (avant != _modePartage) {
      avant.removeListener(_modeChange);
      _modePartage.addListener(_modeChange);
    }
  }

  /// Chercher ↔ Publier : le contenu change, la fiche prend la hauteur du nouveau mode.
  void _modeChange() => _ajusterFiche(() {});

  @override
  void dispose() {
    _modePartage.removeListener(_modeChange);
    _attenteFrappe?.cancel();
    _prix.dispose();
    _texteDepart.dispose();
    _texteArrivee.dispose();
    _focusDepart.dispose();
    _focusArrivee.dispose();
    _fiche.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- saisie des lieux

  /// Champ en cours de saisie : `true` départ, `false` arrivée, `null` aucun.
  bool? get _saisie =>
      _focusDepart.hasFocus ? true : (_focusArrivee.hasFocus ? false : null);

  /// Lieux de démo correspondant au texte, puis lieux trouvés sur OpenStreetMap (sans doublons).
  List<Lieu> get _suggestions {
    final demo = lieuxDemoCorrespondants(_requete);
    final adresses = demo.map((l) => l.adresse).toSet();
    return [...demo, ..._resultats.where((l) => adresses.add(l.adresse))];
  }

  void _focusChange({required bool depart}) {
    if (!mounted) return;
    _arreterRecherche();
    if (!(depart ? _focusDepart : _focusArrivee).hasFocus) {
      final texte = depart ? _texteDepart : _texteArrivee;
      if (texte.text.trim().isEmpty) {
        // Champ vidé (× ou à la main) : le lieu est supprimé, avec son repère et le trajet.
        _supprimerLieu(depart: depart);
      } else {
        // Texte tapé sans choisir de suggestion : on remet le lieu déjà choisi.
        texte.text = (depart ? _depart : _arrivee)?.adresse ?? '';
      }
    }
    setState(() {
      _requete = '';
      _resultats = const [];
    });
    _ajusterFiche(() => _ficheDepliee = _saisie != null);
  }

  void _arreterRecherche() {
    _attenteFrappe?.cancel();
    _demandeRecherche++;
    _rechercheEnCours = false;
  }

  /// Hauteur de repos : juste la place du contenu, pour tout montrer sans défiler
  /// (ligne « places | prix » en Publier, durée du trajet quand elle s'affiche…).
  double get _repos {
    final contenu = _hauteurContenu;
    if (contenu == null || _hauteurDispo <= 0) return _ficheRepos;
    final total = contenu + _margesFiche + _zoneSystemeBas;
    return (total / _hauteurDispo).clamp(_ficheMin, _ficheSaisie);
  }

  /// Le contenu a changé de hauteur : la fiche suit, en douceur.
  void _contenuMesure(double hauteur) {
    if (!mounted || (hauteur - (_hauteurContenu ?? -1)).abs() < 0.5) return;
    _ajusterFiche(() => _hauteurContenu = hauteur);
  }

  /// Hauteur max : repos (on ne la tire pas plus haut), ou dépliée pendant la saisie.
  /// Pendant une descente animée, on garde l'ancienne limite pour ne pas sauter.
  double get _ficheMax =>
      _maxPendantDescente ?? (_ficheDepliee ? _ficheSaisie : _repos);

  /// Applique [changement] (saisie ouverte/fermée, mode…) puis amène la fiche,
  /// en douceur, à sa nouvelle hauteur : dépliée pendant la saisie, sinon repos du mode.
  Future<void> _ajusterFiche(VoidCallback changement) async {
    final avant = _fiche.isAttached ? _fiche.size : null;
    setState(() {
      changement();
      _maxPendantDescente = null;
    });
    final cible = _ficheDepliee ? _ficheSaisie : _repos;
    if (avant == null || (avant - cible).abs() < 0.005) return;
    // En descendant, la limite reste à l'ancienne hauteur jusqu'à la fin de l'animation.
    if (avant > cible) setState(() => _maxPendantDescente = avant);
    final jeton = ++_animationFiche;
    await WidgetsBinding.instance.endOfFrame; // la nouvelle limite est en place
    if (!mounted || jeton != _animationFiche || !_fiche.isAttached) return;
    await _fiche.animateTo(
      cible,
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
    if (mounted && jeton == _animationFiche && _maxPendantDescente != null) {
      setState(() => _maxPendantDescente = null);
    }
  }

  /// Texte tapé : suggestions de démo tout de suite, OpenStreetMap après une courte pause.
  void _frappe(String texte) {
    _arreterRecherche();
    final demande = _demandeRecherche;
    final chercher = texte.trim().length >= longueurMinRecherche;
    setState(() {
      _requete = texte;
      _rechercheEnCours = chercher;
      if (!chercher) _resultats = const [];
    });
    if (!chercher) return;
    _attenteFrappe = Timer(const Duration(milliseconds: 350), () async {
      List<Lieu> lieux;
      try {
        lieux = await widget.chercherLieux(texte);
      } catch (_) {
        lieux = const [];
      }
      if (!mounted || demande != _demandeRecherche) return;
      setState(() {
        _resultats = lieux;
        _rechercheEnCours = false;
      });
    });
  }

  /// × : vide le champ et supprime le lieu choisi (le curseur reste pour en écrire un autre).
  void _effacer({required bool depart}) {
    (depart ? _texteDepart : _texteArrivee).clear();
    _supprimerLieu(depart: depart);
    _frappe('');
  }

  void _supprimerLieu({required bool depart}) {
    if ((depart ? _depart : _arrivee) == null) return;
    setState(() => depart ? _depart = null : _arrivee = null);
    _cadrerCarte();
    _calculerItineraire(); // départ ou arrivée manquant : plus de trajet affiché
  }

  /// « Suivant » / « OK » du clavier : prend la première suggestion.
  void _valider({required bool depart}) {
    final suggestions = _suggestions;
    if (_requete.trim().isEmpty || suggestions.isEmpty) return;
    _choisirLieu(suggestions.first, depart: depart);
  }

  void _fermerSaisie() {
    _focusDepart.unfocus();
    _focusArrivee.unfocus();
  }

  void _choisirLieu(Lieu lieu, {required bool depart}) {
    _arreterRecherche();
    setState(() => depart ? _depart = lieu : _arrivee = lieu);
    (depart ? _texteDepart : _texteArrivee).text = lieu.adresse;
    // Comme une appli GPS : après le départ, on enchaîne sur l'arrivée si elle manque.
    final suivant = depart
        ? (_arrivee == null ? _focusArrivee : null)
        : (_depart == null ? _focusDepart : null);
    if (suivant != null) {
      suivant.requestFocus();
    } else {
      _fermerSaisie();
    }
    _cadrerCarte();
    _calculerItineraire();
  }

  /// Icône carte : placer le repère à la main, le nom réel revient dans le champ.
  Future<void> _choisirSurLaCarte({required bool depart}) async {
    _fermerSaisie();
    final lieu = await context.push<Lieu>(
      depart ? Routes.carte : '${Routes.carte}?pour=arrivee',
    );
    if (!mounted || lieu == null) return;
    _choisirLieu(lieu, depart: depart);
  }

  // ---------------------------------------------------------------- actions

  /// Calcule la route réelle dès que départ et arrivée sont connus.
  Future<void> _calculerItineraire() async {
    final depart = _depart, arrivee = _arrivee;
    final demande = ++_demandeItineraire;
    final complet = depart != null && arrivee != null;
    setState(() {
      _itineraire = null;
      _calculItineraire = complet;
    });
    if (!complet) return;

    Itineraire? resultat;
    try {
      resultat = await widget.chargerItineraire(depart, arrivee);
    } catch (_) {
      resultat = null;
    }
    if (!mounted || demande != _demandeItineraire) return;
    setState(() {
      _itineraire = resultat;
      _calculItineraire = false;
    });
    _cadrerCarte();
  }

  void _cadrerCarte() {
    if (!widget.afficherCarte) return;
    final points =
        _itineraire?.points ??
        [_depart, _arrivee].whereType<Lieu>().map(_latLng).toList();
    if (points.length >= 2) {
      _carte.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: const EdgeInsets.fromLTRB(48, 96, 48, 420),
        ),
      );
    } else if (points.length == 1) {
      _carte.move(points.first, 14);
    }
  }

  Future<void> _choisirDateHeure() async {
    final maintenant = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _dateHeure,
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: maintenant.add(const Duration(days: 60)),
    );
    if (!mounted || date == null) return;
    final heure = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateHeure),
    );
    if (!mounted || heure == null) return;
    setState(
      () => _dateHeure = DateTime(
        date.year,
        date.month,
        date.day,
        heure.hour,
        heure.minute,
      ),
    );
  }

  bool _lieuxValides() {
    if (_depart != null && _arrivee != null) return true;
    _message(tr('Choisissez un départ et une arrivée.'));
    return false;
  }

  void _chercher() {
    if (!_lieuxValides()) return;
    rechercheCourante.value = RechercheTrajet(
      depart: _depart!,
      arrivee: _arrivee!,
    );
    context.go('${Routes.offres}?filtre=monTrajet');
  }

  Future<void> _publier() async {
    if (_publicationEnCours || !_lieuxValides()) return;
    final prix = double.tryParse(_prix.text.replaceAll(',', '.'));
    if (prix == null || prix < 0) {
      _message(tr('Indiquez un prix valide.'));
      return;
    }
    // Mêmes règles que le serveur, vérifiées avant d'envoyer (heure passée, prix trop élevé…).
    final regle = reglePublicationEnfreinte(
      depart: _depart!,
      arrivee: _arrivee!,
      dateHeure: _dateHeure,
      places: _places,
      prix: prix,
    );
    if (regle != null) {
      _message(messageRegle(regle)!);
      return;
    }
    // 1re publication : CIN + permis obligatoires (fenêtre puis écran Vérification).
    if (!await widget.verifierIdentite(context) || !mounted) return;
    final depart = _depart!, arrivee = _arrivee!;
    setState(() => _publicationEnCours = true);
    try {
      await widget.publierTrajet(
        depart: depart,
        arrivee: arrivee,
        dateHeure: _dateHeure,
        places: _places,
        prix: prix,
      );
      offresModifiees.value++; // la page Offres se recharge
      if (!mounted) return;
      _message(
        tr('Trajet publié : {depart} → {arrivee}', {
          'depart': depart.adresse,
          'arrivee': arrivee.adresse,
        }),
      );
    } catch (e) {
      if (mounted) _message(messageErreurTrajets(e));
    } finally {
      if (mounted) setState(() => _publicationEnCours = false);
    }
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texte)));
  }

  // ---------------------------------------------------------------- interface

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: widget.afficherCarte
                ? _buildCarte()
                : const ColoredBox(color: CargoColors.surface2),
          ),
          // Logo CarGo en petit, centré en haut, posé sur la carte (sans fond).
          // IgnorePointer : on peut toujours déplacer la carte en touchant le logo.
          Positioned(
            top: MediaQuery.paddingOf(context).top + 12,
            left: 0,
            right: 0,
            child: const IgnorePointer(
              child: Center(
                child: LogoAccueil(
                  key: Key('logo-accueil'),
                  taille: tailleLogoAccueil,
                ),
              ),
            ),
          ),
          // Menu ☰ (Dev C, features/menu) en haut à gauche, posé sur la carte.
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            left: 12,
            child: const BoutonMenu(),
          ),
          // Crédit obligatoire de la carte : en haut à droite, jamais caché par la fiche ou la barre.
          Positioned(
            top: MediaQuery.paddingOf(context).top + 8,
            right: 12,
            child: const CreditCarte(),
          ),
          LayoutBuilder(
            builder: (context, contraintes) {
              _hauteurDispo = contraintes.maxHeight;
              return _buildFicheGlissante();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFicheGlissante() => DraggableScrollableSheet(
    controller: _fiche,
    initialChildSize: _repos,
    minChildSize: _ficheMin,
    maxChildSize: _ficheMax,
    // Fiche flottante en verre liquide : la carte reste visible, floutée, derrière.
    // La carte passe sous la barre du bas : la fiche s'arrête au-dessus (marge basse du Scaffold).
    builder: (context, scroll) {
      _zoneSystemeBas = MediaQuery.paddingOf(context).bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 12 + _zoneSystemeBas),
        child: VerreLiquide(
          flou: 22,
          borderRadius: const BorderRadius.all(Radius.circular(34)),
          child: ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 20),
            children: [
              // Contenu mesuré : la fiche prend exactement sa hauteur au repos.
              _MesureHauteur(
                onHauteur: _contenuMesure,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _buildFiche(),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );

  Widget _buildCarte() {
    return FlutterMap(
      mapController: _carte,
      options: const MapOptions(initialCenter: _centreTunis, initialZoom: 12),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'tn.supcom.cargo.cargo',
        ),
        if (_depart != null && _arrivee != null)
          PolylineLayer(polylines: [_trace()]),
        MarkerLayer(
          markers: [
            if (_maPosition != null)
              Marker(
                key: const Key('ma-position'),
                point: _maPosition!,
                width: 40,
                height: 40,
                child: const PointMaPosition(),
              ),
            if (_depart != null) _repere(_depart!, CargoColors.go),
            if (_arrivee != null) _repere(_arrivee!, CargoColors.blue),
          ],
        ),
      ],
    );
  }

  /// Route réelle (trait plein bordé, comme une appli GPS) ; sinon, pointillés à vol d'oiseau
  /// pendant le calcul ou si aucune route n'est disponible.
  Polyline _trace() {
    final it = _itineraire;
    if (it != null) {
      return Polyline(
        points: it.points,
        color: CargoColors.go,
        strokeWidth: 6,
        borderColor: CargoColors.goDark,
        borderStrokeWidth: 2,
        strokeCap: StrokeCap.round,
        strokeJoin: StrokeJoin.round,
      );
    }
    return Polyline(
      points: [_latLng(_depart!), _latLng(_arrivee!)],
      color: CargoColors.go.withValues(alpha: 0.7),
      strokeWidth: 4,
      pattern: const StrokePattern.dotted(),
    );
  }

  Marker _repere(Lieu lieu, Color couleur) => Marker(
    point: _latLng(lieu),
    width: 40,
    height: 40,
    alignment: Alignment.topCenter,
    child: Icon(Icons.location_on, color: couleur, size: 40),
  );

  List<Widget> _buildFiche() {
    final publier = _mode == ModeAccueil.publier;
    return [
      Center(
        child: Container(
          width: 40,
          height: 5,
          decoration: BoxDecoration(
            color: VerreCouleurs.poignee,
            borderRadius: BorderRadius.circular(99),
          ),
        ),
      ),
      const SizedBox(height: 14),
      Text(
        publier ? tr('Proposez un trajet') : tr('Où allez-vous ?'),
        style: CargoTheme.display(22),
      ),
      const SizedBox(height: 14),
      // La barre du bas suit ce choix (voir mode_app.dart).
      _SelecteurMode(mode: _mode, onChoisir: (m) => _modePartage.value = m),
      const SizedBox(height: 14),
      // Toucher hors de ce bloc (carte, bouton…) ferme la saisie ; les suggestions en font partie.
      TextFieldTapRegion(
        child: Column(
          children: [
            // Départ et Arrivée dans un seul bloc de verre.
            AnimatedContainer(
              key: const Key('bloc-lieux'),
              duration: _animation,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              decoration: BoxDecoration(
                color: VerreCouleurs.champ,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: _saisie != null ? CargoColors.go : VerreCouleurs.bord,
                  width: _saisie != null ? 1.5 : 1,
                ),
              ),
              child: Column(
                children: [
                  _champ(depart: true),
                  const Divider(
                    height: 1,
                    thickness: 1,
                    indent: 38,
                    color: VerreCouleurs.separateur,
                  ),
                  _champ(depart: false),
                ],
              ),
            ),
            _Suggestions(
              ouvert: _saisie != null,
              requete: _requete,
              lieux: _suggestions,
              rechercheEnCours: _rechercheEnCours,
              onChoisir: (l) => _choisirLieu(l, depart: _saisie ?? true),
              // « Ma position » en tête des suggestions du départ, avant de taper.
              maPosition: _saisie == true && _requete.trim().isEmpty,
              localisationEnCours: _localisationEnCours,
              onMaPosition: _utiliserMaPosition,
            ),
          ],
        ),
      ),
      if (_depart != null && _arrivee != null) ...[
        const SizedBox(height: 10),
        _ResumeItineraire(
          key: const Key('resume-itineraire'),
          enCours: _calculItineraire,
          itineraire: _itineraire,
        ),
      ],
      const SizedBox(height: 10),
      _Tuile(
        icone: Icons.schedule,
        couleurIcone: CargoColors.amber,
        label: publier ? tr('Départ le') : tr('Partir vers'),
        valeur: _formatDateHeure(_dateHeure),
        onTap: _choisirDateHeure,
      ),
      if (publier) ...[
        const SizedBox(height: 10),
        Row(
          children: [
            // Places un peu plus larges que le prix (55 % / 45 %).
            Expanded(flex: flexPlaces, child: _buildPlaces()),
            const SizedBox(width: 10),
            Expanded(
              flex: flexPrix,
              child: TextField(
                key: const Key('champ-prix'),
                controller: _prix,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: tr('Prix / place'),
                  labelStyle: const TextStyle(color: CargoColors.text),
                  suffixText: tr('DT'),
                  fillColor: VerreCouleurs.champ,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: VerreCouleurs.bord),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: 16),
      CargoButton(
        label: publier ? tr('Publier le trajet') : tr('Chercher un trajet'),
        onPressed: publier ? _publier : _chercher,
        loading: publier && _publicationEnCours,
      ),
    ];
  }

  Widget _champ({required bool depart}) {
    final texte = depart ? _texteDepart : _texteArrivee;
    return _ChampSaisie(
      key: Key(depart ? 'champ-depart' : 'champ-arrivee'),
      label: depart ? tr('Départ') : tr('Arrivée'),
      couleur: depart ? CargoColors.go : CargoColors.blue,
      controller: texte,
      focusNode: depart ? _focusDepart : _focusArrivee,
      actif: _saisie == depart,
      action: depart ? TextInputAction.next : TextInputAction.done,
      onChanged: _frappe,
      onSubmitted: () => _valider(depart: depart),
      onEffacer: () => _effacer(depart: depart),
      onCarte: () => _choisirSurLaCarte(depart: depart),
      onTapOutside: _fermerSaisie,
    );
  }

  Widget _buildPlaces() {
    return Container(
      key: const Key('bloc-places'),
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: VerreCouleurs.champ,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: VerreCouleurs.bord),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: tr('Moins de places'),
            onPressed: _places > 1 ? () => setState(() => _places--) : null,
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: Text(
              _places > 1
                  ? tr('{n} places', {'n': _places})
                  : tr('{n} place', {'n': _places}),
              key: const Key('nb-places'),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            tooltip: tr('Plus de places'),
            onPressed: _places < 8 ? () => setState(() => _places++) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }
}

LatLng _latLng(Lieu l) => LatLng(l.latitude, l.longitude);

String _formatDateHeure(DateTime d) {
  String deux(int n) => n.toString().padLeft(2, '0');
  final auj = DateTime.now();
  final demain = auj.add(const Duration(days: 1));
  bool memeJour(DateTime a) =>
      a.year == d.year && a.month == d.month && a.day == d.day;
  final jour = memeJour(auj)
      ? tr("Aujourd'hui")
      : memeJour(demain)
      ? tr('Demain')
      : '${deux(d.day)}/${deux(d.month)}';
  return '$jour · ${deux(d.hour)}:${deux(d.minute)}';
}

/// Sélecteur Chercher / Publier : pilule de verre, capsule de verre clair qui glisse sous le choix.
class _SelecteurMode extends StatelessWidget {
  const _SelecteurMode({required this.mode, required this.onChoisir});
  final ModeAccueil mode;
  final ValueChanged<ModeAccueil> onChoisir;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: VerreCouleurs.champ,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: VerreCouleurs.bord),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: _animation,
            curve: Curves.easeOutCubic,
            alignment: mode == ModeAccueil.publier
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: const FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: SizedBox.expand(
                key: Key('capsule-mode'),
                child: VerreLiquide(
                  teinte: TeinteVerre.clair,
                  borderRadius: BorderRadius.all(Radius.circular(99)),
                  child: SizedBox.expand(),
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Row(
              children: [
                for (final (m, texte) in [
                  (ModeAccueil.chercher, tr('Chercher')),
                  (ModeAccueil.publier, tr('Publier')),
                ])
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: m == mode,
                      child: InkWell(
                        customBorder: const StadiumBorder(),
                        onTap: () => onChoisir(m),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: _animation,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: m == mode
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                              color: CargoColors.text,
                            ),
                            child: Text(texte),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Distance et durée par la route, ou état du calcul.
class _ResumeItineraire extends StatelessWidget {
  const _ResumeItineraire({
    super.key,
    required this.enCours,
    required this.itineraire,
  });
  final bool enCours;
  final Itineraire? itineraire;

  @override
  Widget build(BuildContext context) {
    final it = enCours ? null : itineraire;
    final Widget icone;
    final String texte;
    if (enCours) {
      icone = const SizedBox.square(
        dimension: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: CargoColors.go),
      );
      texte = tr("Calcul de l'itinéraire…");
    } else if (it != null) {
      icone = const Icon(Icons.directions_car, color: CargoColors.go, size: 20);
      texte = it.resume;
    } else {
      icone = const Icon(
        Icons.info_outline,
        color: CargoColors.muted,
        size: 20,
      );
      texte = tr("Itinéraire routier indisponible — tracé à vol d'oiseau");
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: VerreCouleurs.champ,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: it != null
              ? CargoColors.go.withValues(alpha: 0.4)
              : VerreCouleurs.bord,
        ),
      ),
      child: Row(
        children: [
          icone,
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              texte,
              style: TextStyle(
                color: it != null ? CargoColors.text : CargoColors.muted,
                fontSize: 15,
                fontWeight: it != null ? FontWeight.w600 : null,
              ),
            ),
          ),
          if (it != null)
            Text(
              tr('par la route'),
              style: const TextStyle(color: CargoColors.text, fontSize: 12),
            ),
        ],
      ),
    );
  }
}

/// Champ « Départ » / « Arrivée » où l'on écrit directement.
/// Au repos : icône du champ ; en saisie : loupe, bordure verte et icône carte à droite.
class _ChampSaisie extends StatelessWidget {
  const _ChampSaisie({
    super.key,
    required this.label,
    required this.couleur,
    required this.controller,
    required this.focusNode,
    required this.actif,
    required this.action,
    required this.onChanged,
    required this.onSubmitted,
    required this.onEffacer,
    required this.onCarte,
    required this.onTapOutside,
  });
  final String label;

  final Color couleur;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool actif;
  final TextInputAction action;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;
  final VoidCallback onEffacer;
  final VoidCallback onCarte;
  final VoidCallback onTapOutside;

  static Widget _apparition(Widget child, Animation<double> a) =>
      FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.6, end: 1.0).animate(a),
          child: child,
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Ligne du bloc de verre : drapeau (🚩 / 🏁), étiquette en majuscules, lieu en dessous.
    // Toucher n'importe où sur la ligne (étiquette comprise) ouvre la saisie.
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: focusNode.requestFocus,
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            SizedBox(
              width: 24,
              child: Center(
                child: AnimatedSwitcher(
                  duration: _animation,
                  transitionBuilder: _apparition,
                  child: actif
                      ? const Icon(
                          Icons.search,
                          key: ValueKey('loupe'),
                          color: CargoColors.text,
                          size: 22,
                        )
                      : Icon(
                          iconeRepere,
                          key: const ValueKey('repos'),
                          color: couleur,
                          size: 22,
                        ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: MergeSemantics(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w500,
                        color: actif ? CargoColors.go : CargoColors.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    TextField(
                      controller: controller,
                      focusNode: focusNode,
                      textInputAction: action,
                      textCapitalization: TextCapitalization.sentences,
                      autocorrect: false,
                      maxLines: 1,
                      cursorColor: CargoColors.go,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: CargoColors.text,
                      ),
                      onChanged: onChanged,
                      onSubmitted: (_) => onSubmitted(),
                      onEditingComplete:
                          () {}, // le choix du lieu décide où va le curseur
                      onTapOutside: (_) => onTapOutside(),
                      decoration: const InputDecoration(
                        filled: false,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AnimatedSize(
              duration: _animation,
              curve: Curves.easeOutCubic,
              child: AnimatedSwitcher(
                duration: _animation,
                transitionBuilder: _apparition,
                child: actif
                    ? Row(
                        key: const ValueKey('outils'),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (controller.text.isNotEmpty) ...[
                            const SizedBox(width: 4), // écart avec le texte : on ne touche pas le texte par erreur
                            // Zone de toucher de 48 × 48 (taille minimale recommandée pour un doigt).
                            IconButton(
                              tooltip: tr('Effacer'),
                              visualDensity: VisualDensity.standard,
                              constraints: const BoxConstraints.tightFor(
                                width: 48,
                                height: 48,
                              ),
                              onPressed: onEffacer,
                              icon: const Icon(
                                Icons.close,
                                color: CargoColors.text2,
                                size: 22,
                              ),
                            ),
                          ],
                          _BoutonCarte(couleur: couleur, onTap: onCarte),
                        ],
                      )
                    : const SizedBox.shrink(key: ValueKey('vide')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Petite vignette « carte + repère » : choisir le lieu à la main sur la carte.
class _BoutonCarte extends StatelessWidget {
  const _BoutonCarte({required this.couleur, required this.onTap});
  final Color couleur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tr('Choisir sur la carte'),
      child: Material(
        color: VerreCouleurs.champ,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: VerreCouleurs.bord),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: 46,
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.map, color: CargoColors.line, size: 34),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Icon(Icons.location_on, color: couleur, size: 24),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Suggestions sous les champs : s'ouvrent en glissant pendant la saisie.
class _Suggestions extends StatelessWidget {
  const _Suggestions({
    required this.ouvert,
    required this.requete,
    required this.lieux,
    required this.rechercheEnCours,
    required this.onChoisir,
    required this.maPosition,
    required this.localisationEnCours,
    required this.onMaPosition,
  });
  final bool ouvert;
  final String requete;
  final List<Lieu> lieux;
  final bool rechercheEnCours;
  final ValueChanged<Lieu> onChoisir;

  /// Ligne « Ma position » affichée en premier.
  final bool maPosition;
  final bool localisationEnCours;
  final VoidCallback onMaPosition;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: !ouvert
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Container(
                key: const Key('suggestions-lieux'),
                width: double.infinity,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: VerreCouleurs.champ,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: VerreCouleurs.bord),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (maPosition)
                      _LigneMaPosition(
                        enCours: localisationEnCours,
                        onTap: onMaPosition,
                      ),
                    if (requete.trim().isEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
                        child: Text(
                          tr('Lieux proposés'),
                          style: TextStyle(
                            color: CargoColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    for (final (i, lieu) in lieux.indexed)
                      _LigneSuggestion(
                        key: Key('suggestion-${lieu.adresse}'),
                        lieu: lieu,
                        rang: i,
                        onTap: () => onChoisir(lieu),
                      ),
                    if (rechercheEnCours)
                      _LigneInfo(
                        icone: SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: CargoColors.go,
                          ),
                        ),
                        texte: tr('Recherche sur OpenStreetMap…'),
                      )
                    else if (lieux.isEmpty)
                      _LigneInfo(
                        icone: Icon(
                          Icons.map_outlined,
                          color: CargoColors.muted,
                          size: 20,
                        ),
                        texte: tr(
                          "Aucun lieu trouvé — touchez l'icône carte pour le placer vous-même.",
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

/// Une suggestion : nom en gras, quartier / ville en dessous. Apparaît en glissant vers le haut.
class _LigneSuggestion extends StatelessWidget {
  const _LigneSuggestion({
    super.key,
    required this.lieu,
    required this.rang,
    required this.onTap,
  });
  final Lieu lieu;
  final int rang;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final virgule = lieu.adresse.indexOf(', ');
    final nom = virgule < 0 ? lieu.adresse : lieu.adresse.substring(0, virgule);
    final zone = virgule < 0 ? null : lieu.adresse.substring(virgule + 2);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 180 + 35 * rang.clamp(0, 8)),
      curve: Curves.easeOutCubic,
      builder: (_, v, child) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - v)),
          child: child,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: VerreCouleurs.champ,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.place_outlined,
                  color: CargoColors.text2,
                  size: 20,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: CargoColors.text,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (zone != null)
                      Text(
                        zone,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: CargoColors.muted,
                          fontSize: 13,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Ma position » : le départ est la position GPS du téléphone.
class _LigneMaPosition extends StatelessWidget {
  const _LigneMaPosition({required this.enCours, required this.onTap});
  final bool enCours;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('suggestion-ma-position'),
      onTap: enCours ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: CargoColors.blue.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: enCours
                  ? const Padding(
                      padding: EdgeInsets.all(9),
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: CargoColors.blue,
                      ),
                    )
                  : const Icon(
                      Icons.my_location,
                      color: CargoColors.blue,
                      size: 20,
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Ma position'),
                    style: const TextStyle(
                      color: CargoColors.text,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    enCours
                        ? tr('Localisation en cours…')
                        : tr('Partir de là où vous êtes'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: CargoColors.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LigneInfo extends StatelessWidget {
  const _LigneInfo({required this.icone, required this.texte});
  final Widget icone;
  final String texte;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          SizedBox(width: 36, child: Center(child: icone)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              texte,
              style: const TextStyle(color: CargoColors.muted, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tuile extends StatelessWidget {
  const _Tuile({
    required this.icone,
    required this.couleurIcone,
    required this.label,
    required this.onTap,
    this.valeur,
  });
  final IconData icone;
  final Color couleurIcone;
  final String label;
  final String? valeur;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Pilule de verre : icône, libellé, valeur alignée à droite.
    return Material(
      color: VerreCouleurs.champ,
      shape: const StadiumBorder(side: BorderSide(color: VerreCouleurs.bord)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  icone,
                  color: couleurIcone,
                  size: icone == Icons.circle ? 12 : 20,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(color: CargoColors.text, fontSize: 14),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    valeur ?? '',
                    textAlign: TextAlign.right,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: valeur == null
                          ? CargoColors.muted
                          : CargoColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Signale la hauteur de son enfant après chaque mise en page où elle change.
class _MesureHauteur extends SingleChildRenderObjectWidget {
  const _MesureHauteur({required this.onHauteur, required super.child});
  final ValueChanged<double> onHauteur;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMesureHauteur(onHauteur);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMesureHauteur renderObject,
  ) => renderObject.onHauteur = onHauteur;
}

class _RenderMesureHauteur extends RenderProxyBox {
  _RenderMesureHauteur(this.onHauteur);
  ValueChanged<double> onHauteur;
  double? _derniere;

  @override
  void performLayout() {
    super.performLayout();
    final hauteur = size.height;
    if (hauteur == _derniere) return;
    _derniere = hauteur;
    // Pas de setState pendant la mise en page : on prévient après l'image.
    WidgetsBinding.instance.addPostFrameCallback((_) => onHauteur(hauteur));
  }
}
