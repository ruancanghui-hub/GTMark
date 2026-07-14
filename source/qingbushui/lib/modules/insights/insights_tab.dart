import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app/qing_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/insight_articles.dart';
import 'insight_detail_page.dart';
import '../../shared/assets/qw_assets.dart';
import '../../shared/widgets/qw_asset_icon.dart';
import '../../shared/widgets/qw_bottom_nav.dart';
import '../../shared/widgets/qw_screen_shell.dart';

class InsightsTab extends StatelessWidget {
  const InsightsTab({super.key, required this.onNavTap});

  final ValueChanged<int> onNavTap;

  static const _sections = [
    (
      InsightSection.waterDrinking,
      QwAssets.insightWaterBalance,
      [
        InsightArticle.avoidMistakes,
        InsightArticle.bestTimes,
        InsightArticle.replaceBeverages,
      ],
    ),
    (
      InsightSection.beautySkincare,
      QwAssets.insightSkinHydration,
      [
        InsightArticle.skinBenefits,
        InsightArticle.wrinkleSchedule,
        InsightArticle.glowingSkin,
      ],
    ),
    (
      InsightSection.selfCare,
      QwAssets.insightSelfCare,
      [
        InsightArticle.sleepHydration,
        InsightArticle.alcoholBalance,
        InsightArticle.dailyRitual,
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: QwScreenShell(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                l10n.insights,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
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
                            itemBuilder: (context, j) => _insightCard(
                              context,
                              section,
                              cards[j],
                              asset,
                              j,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            QwBottomNav(
              index: 2,
              onTap: onNavTap,
              onAdd: () => Modular.to.pushNamed('/drink/select'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _insightCard(
    BuildContext context,
    InsightSection section,
    InsightArticle article,
    String asset,
    int index,
  ) {
    final l10n = AppLocalizations.of(context);
    final title = l10n.insightArticleTitle(article);
    final summary = l10n.insightContent(article).summary;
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
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        QwColors.skyMid.withValues(alpha: 0.28),
                        Colors.white.withValues(alpha: 0.82),
                      ],
                    ),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: _InsightCoverArt(
                    key: ValueKey('insight-cover-${article.name}'),
                    asset: asset,
                    label: '$title auto cover',
                    section: section,
                    index: index,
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
  const _InsightCoverArt({
    super.key,
    required this.asset,
    required this.label,
    required this.section,
    required this.index,
  });

  final String asset;
  final String label;
  final InsightSection section;
  final int index;

  @override
  Widget build(BuildContext context) {
    final palette = switch (section) {
      InsightSection.waterDrinking => (
        const Color(0xFF9DDAFF),
        const Color(0xFFE8F8FF),
      ),
      InsightSection.beautySkincare => (
        const Color(0xFFFFC6DC),
        const Color(0xFFFFF1F6),
      ),
      InsightSection.selfCare => (
        const Color(0xFFFFDE8B),
        const Color(0xFFEAF6FF),
      ),
    };
    final alignment = [
      const Alignment(-0.42, 0.06),
      const Alignment(0.36, -0.04),
      const Alignment(0, 0.02),
    ][index % 3];
    final accentAlignment = [
      Alignment.topRight,
      Alignment.bottomLeft,
      Alignment.topLeft,
    ][index % 3];

    return Semantics(
      label: label,
      image: true,
      child: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: alignment,
                  radius: 1.1,
                  colors: [
                    palette.$1.withValues(alpha: 0.42),
                    palette.$2.withValues(alpha: 0.86),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: accentAlignment,
            child: Container(
              width: 44,
              height: 44,
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.68),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white),
              ),
            ),
          ),
          Align(
            alignment: alignment,
            child: Transform.rotate(
              angle: (index - 1) * 0.08,
              child: QwAssetIcon(
                asset: asset,
                label: '',
                size: index == 1 ? 112 : 122,
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 8,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.9),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white),
              ),
              child: Center(
                child: Text(
                  '0${index + 1}',
                  style: const TextStyle(
                    color: QwColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
