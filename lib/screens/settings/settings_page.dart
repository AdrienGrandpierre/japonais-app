import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/decorations.dart';
import '../../widgets/ui_kit.dart';

/// Paramètres : réinitialisation des scores de chaque quiz (avec confirmation).
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onResetPhrases,
    required this.onResetReading,
    required this.onBack,
  });

  final VoidCallback onResetPhrases;
  final VoidCallback onResetReading;
  final VoidCallback onBack;

  Future<void> _confirmReset(
    BuildContext context, {
    required String quiz,
    required VoidCallback onConfirm,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: Text(
          'Réinitialiser $quiz ?',
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
          ),
        ),
        content: const Text(
          'Toute la progression de ce quiz sera remise à zéro. '
          'Cette action est irréversible.',
          style: TextStyle(fontSize: 15, color: AppColors.navy),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(
              'Oui',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    onConfirm();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Progression de $quiz réinitialisée.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          SectionHeader(title: 'Paramètres', onBack: onBack),
          // Petit jardin (étang, cerisier, lanterne) collé en bas, 14 px
          // sous le haut de la barre du bas.
          Expanded(
            child: LandscapeBackdrop(
              landscape: const GardenScene(),
              sink: 14,
              child: _buildList(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        24 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        const CategoryTitle('Progression'),
        const SizedBox(height: 10),
        SoftCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _SettingsRow(
                icon: Icons.chat_bubble_outline,
                title: 'Réinitialiser le quiz Phrases',
                subtitle: 'Remet à zéro les scores des phrases',
                onTap: () => _confirmReset(
                  context,
                  quiz: 'le quiz Phrases',
                  onConfirm: onResetPhrases,
                ),
              ),
              const Divider(indent: 16, endIndent: 16),
              _SettingsRow(
                icon: Icons.signpost_outlined,
                title: 'Réinitialiser le quiz Lecture',
                subtitle: 'Remet à zéro les scores des mots',
                onTap: () => _confirmReset(
                  context,
                  quiz: 'le quiz Lecture',
                  onConfirm: onResetReading,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Ligne cliquable : icône, titre, sous-titre, chevron.
class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
                boxShadow: AppColors.paperShadowLight,
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
