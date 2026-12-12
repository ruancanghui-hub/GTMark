import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../core/characters/character_catalog.dart';
import '../../core/hydration/hydration_store.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/visuals/qw_character_fill.dart';

Future<void> showCollectionSheet(
  BuildContext context, {
  required double heroProgress,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => CollectionSheet(heroProgress: heroProgress),
  );
}

class CollectionSheet extends StatelessWidget {
  const CollectionSheet({super.key, required this.heroProgress});

  final double heroProgress;

  @override
  Widget build(BuildContext context) {
    final store = HydrationStore.of();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final height = MediaQuery.sizeOf(context).height * 0.78;

        return Container(
          height: height,
          decoration: const BoxDecoration(
            color: Color(0xFF0E7CC8),
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    l10n.collectionTitle,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 220,
                child: QwCharacterFill(
                  progress: heroProgress,
                  percent: (heroProgress * 100).round(),
                ),
              ),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
                    itemCount: CharacterCatalog.all.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final character = CharacterCatalog.all[index];
                      final name = character.localizedName(
                        isZh: l10n.isZh,
                        isJa: l10n.isJa,
                      );
                      final unlocked = store.isCharacterUnlocked(character.id);
                      return Container(
                        key: ValueKey('character-${character.id}'),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: QwColors.surfaceBlue.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: unlocked
                                  ? QwColors.primary
                                  : const Color(0xFFB7C0CD),
                              child: Text(
                                name.isEmpty ? '?' : name.substring(0, 1),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  color: QwColors.ink,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            Text(
                              unlocked ? l10n.unlocked : l10n.locked,
                              style: TextStyle(
                                color: unlocked
                                    ? QwColors.primary
                                    : QwColors.muted,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
