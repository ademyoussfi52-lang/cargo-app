// Thème CarGo : noir + vert (identique aux maquettes Figma / présentation).
// FICHIER PARTAGÉ — toute modification passe par une PR dédiée (voir docs/WORKFLOW.md).
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CargoColors {
  static const bg = Color(0xFF070707);
  static const surface = Color(0xFF12161C);
  static const surface2 = Color(0xFF1A2028);
  static const line = Color(0xFF2A3038);
  static const go = Color(0xFF2FE07A); // vert CarGo
  static const goDark = Color(0xFF062312);
  static const text = Color(0xFFEEF3F0);
  static const text2 = Color(0xFFC4CED5);
  static const muted = Color(0xFF7F8B95);
  static const blue = Color(0xFF4C8DFF); // repère d'arrivée
  static const amber = Color(0xFFFFB23F); // heure
  static const danger = Color(0xFFFF5D5D);

  // Verre liquide (voir core/widgets/verre_liquide.dart).
  static const verreChamp = Color(0x0FFFFFFF); // blanc 6 % : champs, tuiles
  static const verreBord = Color(0x29FFFFFF); // blanc 16 % : bords fins
  static const verreActif = Color(0x3DFFFFFF); // blanc 24 % : segment choisi
}

class CargoTheme {
  /// Titres : Unbounded · Texte : Geist (Google Fonts).
  static TextStyle display(double size, {Color color = CargoColors.text}) =>
      GoogleFonts.getFont(
        'Unbounded',
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
      );

  static ThemeData get dark {
    final base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: CargoColors.bg,
      colorScheme: const ColorScheme.dark(
        primary: CargoColors.go,
        onPrimary: CargoColors.goDark,
        surface: CargoColors.surface,
        onSurface: CargoColors.text,
        error: CargoColors.danger,
      ),
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.getFont('Geist').fontFamily,
        bodyColor: CargoColors.text,
        displayColor: CargoColors.text,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CargoColors.verreChamp,
        labelStyle: const TextStyle(color: CargoColors.text2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.verreBord),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.verreBord),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: CargoColors.go, width: 1.5),
        ),
      ),
      // Sélecteurs (ex. Toutes / Pour mon trajet) : pilule de verre.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: CargoColors.verreChamp,
          foregroundColor: CargoColors.text,
          selectedBackgroundColor: CargoColors.verreActif,
          selectedForegroundColor: CargoColors.text,
          side: const BorderSide(color: CargoColors.verreBord),
          shape: const StadiumBorder(),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: CargoColors.surface,
        indicatorColor: Color(0x332FE07A),
      ),
    );
  }
}
