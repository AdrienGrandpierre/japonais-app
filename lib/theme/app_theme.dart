import 'package:flutter/material.dart';

/// Palette Hanasō : bleu ciel, blanc, touches de sakura.
abstract final class AppColors {
  static const background = Color(0xFFEEF5FC);
  static const navy = Color(0xFF1B3B6F);
  static const primary = Color(0xFF1F6FD1);
  static const primaryLight = Color(0xFF3B8FE8);
  static const primarySoft = Color(0xFFE3EEFB);
  static const border = Color(0xFFDCE8F5);
  static const muted = Color(0xFF5D6B82);

  static const sakura = Color(0xFFF6B3C4);
  static const sakuraDeep = Color(0xFFE47A98);
  static const sakuraSoft = Color(0xFFFDEEF2);
  static const branch = Color(0xFF6B4A3A);
  static const red = Color(0xFFE0403A);

  static const success = Color(0xFF23863F);
  static const successSoft = Color(0xFFE5F6E9);
  static const error = Color(0xFFD93F45);
  static const errorSoft = Color(0xFFFDE8E8);

  /// Contours fins (1 px) des réponses QCM et de la carte de résultat.
  static const successChoiceBorder = Color(0xFFA5D8B3);
  static const errorChoiceBorder = Color(0xFFF1B1B3);
  static const successCardBorder = Color(0xFFBFE3CA);
  static const errorCardBorder = Color(0xFFF6CACB);
  static const orange = Color(0xFFE58A1F);
  static const orangeSoft = Color(0xFFFFF0DD);

  /// Étiquettes (chips) lisibles : registre familier, formes et « Poli ».
  static const familiarText = Color(0xFF8F4D00);
  static const familiarSoft = Color(0xFFF3E4CF);
  static const chipBlueText = Color(0xFF1A5DB2);
  static const chipBlueSoft = Color(0xFFCDE0F7);

  /// Bleu nuit des ombres « papier découpé ».
  static const paperShade = Color(0xFF1E3F73);

  /// Ombre « papier découpé » des cartes, réponses, recherche, onglets et
  /// boutons actifs : un trait net + une ombre portée douce.
  static const paperShadow = [
    BoxShadow(color: Color(0x1F1E3F73), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x261E3F73), offset: Offset(0, 5), blurRadius: 12),
  ];

  /// Ombre légère des boutons audio et pastilles d'icône.
  static const paperShadowLight = [
    BoxShadow(color: Color(0x291E3F73), offset: Offset(0, 1), blurRadius: 3),
  ];

  /// Ombre de l'onglet actif des sélecteurs en pilule.
  static const tabShadow = [
    BoxShadow(color: Color(0x591764AA), offset: Offset(0, 2), blurRadius: 5),
  ];

  /// Ombres de la barre du bas, vers le haut.
  static const navBarShadow = [
    BoxShadow(color: Color(0x1A1E3F73), offset: Offset(0, -1), blurRadius: 2),
    BoxShadow(color: Color(0x241E3F73), offset: Offset(0, -5), blurRadius: 12),
  ];

  static const primaryGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [primaryLight, primary],
  );

  /// Onglet actif des sélecteurs en pilule (bleu ciel → bleu océan).
  static const pillGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5DBBEB), Color(0xFF1483CC)],
  );

  /// Fond « verre givré » des sélecteurs et du bouton Voir la réponse.
  static const frostGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFBFDFF), Color(0xFFEAF3FC)],
  );
}

ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: ThemeData.light().textTheme.apply(
      bodyColor: AppColors.navy,
      displayColor: AppColors.navy,
    ),
    iconTheme: const IconThemeData(color: AppColors.navy),
    dividerTheme: const DividerThemeData(color: AppColors.border, space: 1),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.primarySoft,
      height: 68,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 12,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.navy,
        ),
      ),
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.navy,
        ),
      ),
    ),
  );
}
