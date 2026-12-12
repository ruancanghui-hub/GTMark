import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/insight_articles.dart';
import 'insight_detail_page.dart';
import '../../shared/assets/qw_assets.dart';
import '../../shared/widgets/qw_main_tab_layout.dart';
import '../../shared/widgets/qw_screen_shell.dart';

class InsightsTab extends StatelessWidget {
  const InsightsTab({super.key, this.onNavTap});

  /// When null, renders as a pushed tips page (no bottom nav).
  final ValueChanged<int>? onNavTap;

  static const _sections = [
    (
      InsightSection.waterDrinking,
      QwAssets.insightWaterBalance,
      [
        InsightArticle.avoidMistakes,
        InsightArticle.bestTimes,
        InsightArticle.replaceBeverages,
        InsightArticle.exerciseHydration,
      ],
    ),
    (
      InsightSection.beautySkincare,
      QwAssets.insightSkinHydration,
      [
        InsightArticle.skinBenefits,
        InsightArticle.wrinkleSchedule,
        InsightArticle.glowingSkin,
        InsightArticle.seasonalSkinCare,
      ],
    ),
    (
      InsightSection.selfCare,
      QwAssets.insightSelfCare,
      [
        InsightArticle.sleepHydration,
        InsightArticle.alcoholBalance,
        InsightArticle.dailyRitual,
        InsightArticle.stressAndWater,
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 20, 8),
          child: Row(
            children: [
              if (onNavTap == null)
                IconButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                  ),
                ),
              Expanded(
                child: Text(
                  l10n.tipsTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 8),
            itemCount: _sections.length,
            itemBuilder: (context, i) {
              final (section, asset, cards) = _sections[i];
              final title = l10n.insightSectionTitle(section);
              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 172,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        itemCount: cards.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(width: 12),
                        itemBuilder: (context, j) =>
                            _insightCard(context, section, cards[j], asset),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );

    return Scaffold(
      body: QwScreenShell(
        padding: EdgeInsets.zero,
        child: onNavTap == null
            ? content
            : QwMainTabLayout(
                navIndex: 1,
                onNavTap: onNavTap!,
                child: content,
              ),
      ),
    );
  }

  Widget _insightCard(
    BuildContext context,
    InsightSection section,
    InsightArticle article,
    String asset,
  ) {
    final l10n = AppLocalizations.of(context);
    final title = l10n.insightArticleTitle(article);
    final summary = l10n.insightContent(article).summary;
    final coverAsset = QwAssets.insightCoverFor(article);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _openInsight(context, section, article, asset),
        child: Ink(
          width: 176,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white.withValues(alpha: 0.72)),
            boxShadow: [
              BoxShadow(
                color: QwColors.primaryDeep.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                  child: _InsightCoverArt(
                    key: ValueKey('insight-cover-${article.name}'),
                    asset: coverAsset,
                    label: '$title auto cover',
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Text(
                  summary,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: QwColors.muted,
                    fontSize: 10,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openInsight(
    BuildContext context,
    InsightSection section,
    InsightArticle article,
    String asset,
  ) {
    final l10n = AppLocalizations.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InsightDetailPage(
          article: article,
          asset: asset,
          sectionTitle: l10n.insightSectionTitle(section),
        ),
      ),
    );
  }
}

class _InsightCoverArt extends StatelessWidget {
  const _InsightCoverArt({super.key, required this.asset, required this.label});

  final String asset;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      image: true,
      child: Image.asset(
        asset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        filterQuality: FilterQuality.high,
      ),
    );
  }
}
