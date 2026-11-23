// Navigation (go_router). Barre d'onglets : Accueil · Offres · Demandes · Profil.
// FICHIER PARTAGÉ — pour ajouter une route, PR dédiée (petite) et prévenir l'équipe.
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/connexion_page.dart';
import '../../features/auth/inscription_page.dart';
import '../../features/avis/notation_page.dart';
import '../../features/demandes/demandes_page.dart';
import '../../features/profil/profil_conducteur_page.dart';
import '../../features/profil/profil_page.dart';
import '../../features/profil/verification_page.dart';
import '../../features/trajets/accueil_page.dart';
import '../../features/trajets/carte_page.dart';
import '../../features/trajets/offres_page.dart';

class Routes {
  static const connexion = '/connexion';
  static const inscription = '/inscription';
  static const accueil = '/accueil';
  static const carte = '/carte';
  static const offres = '/offres'; // ?filtre=monTrajet
  static const demandes = '/demandes';
  static const profil = '/profil';
  static const verification = '/verification';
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
    GoRoute(path: Routes.carte, builder: (_, _) => const CartePage()),
    GoRoute(
      path: Routes.verification,
      builder: (_, _) => const VerificationPage(),
    ),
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
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) =>
            shell.goBranch(i, initialLocation: i == shell.currentIndex),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Accueil',
          ),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'Offres'),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            label: 'Demandes',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
