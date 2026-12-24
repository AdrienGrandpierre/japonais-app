import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../widgets/decorations.dart';

/// Écran affiché pendant le chargement des données (pas d'attente ajoutée) :
/// prend le relais de l'écran de lancement natif, avec le vrai logo de l'app.
/// Dégradé clair, branche de cerisier en haut à droite, logo centré à environ
/// 26 % de la hauteur, paysage de l'Accueil collé en bas.
class LaunchView extends StatelessWidget {
  const LaunchView({super.key});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFD5E6F9), Color(0xFFEDF4FB)],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          children: [
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: HomeLandscape(),
            ),
            const Positioned(right: -6, top: 0, child: SakuraBranch()),
            Positioned(
              left: 0,
              right: 0,
              top: box.maxHeight * 0.26,
              child: const Column(
                children: [
                  Text(
                    'Hanasō',
                    style: TextStyle(
                      fontSize: 62,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      color: AppColors.navy,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    '話そう',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                      color: AppColors.red,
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
