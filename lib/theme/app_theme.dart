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

  static const success = Color(0xFF2E9E4F);
  static const successSoft = Color(0xFFE5F6E9);
  static const error = Color(0xFFE5484D);
  static const errorSoft = Color(0xFFFDE8E8);
  static const orange = Color(0xFFE58A1F);
  static const orangeSoft = Color(0xFFFFF0DD);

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

  /// Halo bleu léger autour des éléments « givrés ».
  static List<BoxShadow> get glowShadow => [
    BoxShadow(
      color: primaryLight.withValues(alpha: 0.16),
      blurRadius: 14,
      offset: const Offset(0, 3),
    ),
  ];

  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: primary.withValues(alpha: 0.08),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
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
