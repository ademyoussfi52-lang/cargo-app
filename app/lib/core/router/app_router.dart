// Navigation (go_router). Barre d'onglets selon le mode : Accueil · Offres/Demandes · Profil.
// FICHIER PARTAGÉ — pour ajouter une route, PR dédiée (petite) et prévenir l'équipe.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/connexion_page.dart';
import '../../features/auth/inscription_page.dart';
import '../../features/auth/mot_de_passe_oublie_page.dart';
import '../../features/avis/notation_page.dart';
import '../../features/demandes/demandes_page.dart';
import '../../features/menu/a_propos_page.dart';
import '../../features/menu/aide_page.dart';
import '../../features/menu/conditions_page.dart';
import '../../features/menu/guide_page.dart';
import '../../features/menu/historique_page.dart';
import '../../features/menu/menu_lateral.dart';
import '../../features/menu/parametres_page.dart';
import '../../features/profil/profil_conducteur_page.dart';
import '../../features/profil/profil_page.dart';
import '../../features/profil/verification_page.dart';
import '../../features/trajets/accueil_page.dart';
import '../../features/trajets/barre_onglets.dart';
import '../../features/trajets/carte_page.dart';
import '../../features/trajets/offres_page.dart';

class Routes {
  static const connexion = '/connexion';
  static const inscription = '/inscription';
  static const motDePasseOublie = '/mot-de-passe-oublie';
  static const accueil = '/accueil';
  static const carte = '/carte';
  static const offres = '/offres'; // ?filtre=monTrajet
  static const demandes = '/demandes';
  static const profil = '/profil';
  static const verification = '/verification';
  // Pages du menu ☰ (Dev C).
  static const historique = '/historique';
  static const parametres = '/parametres';
  static const guide = '/guide';
  static const aide = '/aide';
  static const aPropos = '/a-propos';
  static const conditions = '/conditions';
  static String conducteur(String id) => '/conducteur/$id';
  static String notation(String trajetId) => '/notation/$trajetId';
}

final appRouter = GoRouter(
  initialLocation: Routes.connexion,
  routes: [
    GoRoute(path: Routes.connexion, builder: (_, _) => const ConnexionPage()),
    GoRoute(
      path: Routes.inscription,
      builder: (_, _) => const InscriptionPage(),
    ),
    GoRoute(
      path: Routes.motDePasseOublie,
      builder: (_, _) => const MotDePasseOubliePage(),
    ),
    GoRoute(path: Routes.carte, builder: (_, _) => const CartePage()),
    GoRoute(
      path: Routes.verification,
      builder: (_, _) => const VerificationPage(),
    ),
    GoRoute(path: Routes.parametres, builder: (_, _) => const ParametresPage()),
    GoRoute(path: Routes.historique, builder: (_, _) => const HistoriquePage()),
    GoRoute(path: Routes.guide, builder: (_, _) => const GuidePage()),
    GoRoute(path: Routes.aide, builder: (_, _) => const AidePage()),
    GoRoute(path: Routes.aPropos, builder: (_, _) => const AProposPage()),
    GoRoute(path: Routes.conditions, builder: (_, _) => const ConditionsPage()),
    GoRoute(
      path: '/conducteur/:id',
      builder: (_, s) =>
          ProfilConducteurPage(conducteurId: s.pathParameters['id']!),
    ),
    GoRoute(
      path: '/notation/:trajetId',
      builder: (_, s) => NotationPage(trajetId: s.pathParameters['trajetId']!),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _TabsScaffold(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.accueil,
              builder: (_, _) => const AccueilPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.offres,
              builder: (_, s) => OffresPage(
                pourMonTrajet: s.uri.queryParameters['filtre'] == 'monTrajet',
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: Routes.demandes,
              builder: (_, _) => const DemandesPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            // Profil complet quel que soit le mode Chercher / Publier.
            GoRoute(path: Routes.profil, builder: (_, _) => const ProfilPage()),
          ],
        ),
      ],
    ),
  ],
);

class _TabsScaffold extends StatelessWidget {
  const _TabsScaffold({required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // La barre de verre flotte par-dessus les pages : elles passent dessous et gardent
      // en bas une marge de sa hauteur (MediaQuery.paddingOf(context).bottom).
      extendBody: true,
      // Menu ☰ de gauche (Dev C, features/menu) : ouvert par le BoutonMenu de chaque onglet.
      // Pas d'ouverture en glissant du bord : la carte de l'Accueil se déplace au doigt.
      drawer: const MenuLateral(),
      drawerEnableOpenDragGesture: false,
      body: shell,
      // Onglets selon le mode de l'Accueil (Dev B, features/trajets/barre_onglets.dart) :
      // Chercher → Accueil · Offres · Profil ; Publier → Accueil · Demandes · Profil.
      bottomNavigationBar: BarreOnglets(
        indexActif: shell.currentIndex,
        onChoisir: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
