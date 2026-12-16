# CLAUDE.md

Le contexte du projet (architecture, données, logique des modules, conventions) est maintenu dans un seul fichier, partagé avec GitHub Copilot :

@.github/copilot-instructions.md

## Règles pour Claude
- Répondre en français.
- Quand une modification change l'architecture, les données, la navigation ou la logique d'un module, mettre à jour `.github/copilot-instructions.md` (et non ce fichier) pour que Copilot et Claude restent synchronisés.
- Lancer `flutter analyze` après une modification du code Dart.
