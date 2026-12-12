import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../core/challenges/challenge_catalog.dart';
import '../../core/challenges/challenge_progress.dart';
import '../../core/characters/character_catalog.dart';
import '../../core/hydration/hydration_store.dart';
import '../../l10n/app_localizations.dart';
import '../premium/premium_sheet.dart';

Future<void> showChallengesSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => const ChallengesSheet(),
  );
}

class ChallengesSheet extends StatelessWidget {
  const ChallengesSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HydrationStore.of();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final height = MediaQuery.sizeOf(context).height * 0.72;
        final statuses = {
          for (final status in store.challengeStatuses()) status.challengeId: status,
        };

        return Container(
          height: height,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD7DEE8),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 8),
                child: Text(
                  l10n.challengesTitle,
                  style: const TextStyle(
                    color: QwColors.ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 4),
                child: Text(
                  l10n.challengesHint,
                  style: const TextStyle(
                    color: QwColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (!store.isPremium)
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
                  child: TextButton.icon(
                    key: const ValueKey('challenges-premium-hook'),
                    onPressed: () => showPremiumSheet(context),
                    icon: const Icon(Icons.workspace_premium_rounded, size: 18),
                    label: Text(l10n.premiumTitle),
                    style: TextButton.styleFrom(
                      foregroundColor: QwColors.primary,
                      textStyle: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                  itemCount: ChallengeCatalog.all.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final challenge = ChallengeCatalog.all[index];
                    final reward = CharacterCatalog.byId(
                      challenge.rewardCharacterId,
                    );
                    final status = statuses[challenge.id] ??
                        ChallengeStatus(
                          challengeId: challenge.id,
                          current: 0,
                          target: challenge.targetCount,
                          completed: false,
                        );
                    final title = challenge.localizedTitle(
                      isZh: l10n.isZh,
                      isJa: l10n.isJa,
                    );
                    final rewardName = reward.localizedName(
                      isZh: l10n.isZh,
                      isJa: l10n.isJa,
                    );
                    return _ChallengeCard(
                      title: title,
                      subtitle: l10n.challengeReward(rewardName),
                      status: status,
                      progressLabel: l10n.challengeProgress(
                        status.current,
                        status.target,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ChallengeCard extends StatefulWidget {
  const _ChallengeCard({
    required this.title,
    required this.subtitle,
    required this.status,
    required this.progressLabel,
  });

  final String title;
  final String subtitle;
  final ChallengeStatus status;
  final String progressLabel;

  @override
  State<_ChallengeCard> createState() => _ChallengeCardState();
}

class _ChallengeCardState extends State<_ChallengeCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final completed = widget.status.completed;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: _pressed ? 0.98 : 1,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: QwColors.surfaceBlue.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: completed ? QwColors.primary : Colors.white,
              width: completed ? 1.4 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: QwGradients.primary,
                    ),
                    child: Icon(
                      completed ? Icons.check_rounded : Icons.flag_rounded,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: const TextStyle(
                            color: QwColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.subtitle,
                          style: const TextStyle(
                            color: QwColors.muted,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    widget.progressLabel,
                    style: TextStyle(
                      color: completed ? QwColors.primary : QwColors.muted,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  value: widget.status.progress,
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE4ECF5),
                  color: QwColors.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
