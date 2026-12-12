import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../core/hydration/hydration_store.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/assets/qw_assets.dart';
import '../../shared/widgets/qw_asset_icon.dart';

Future<void> showPremiumSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const PremiumSheet(),
  );
}

class PremiumSheet extends StatelessWidget {
  const PremiumSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final store = HydrationStore.of();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final preview = store.premiumPreview;
        final bottom = MediaQuery.paddingOf(context).bottom;

        return Padding(
          padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottom),
          child: Container(
            key: const ValueKey('premium-sheet'),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: QwColors.primaryDeep.withValues(alpha: 0.18),
                  blurRadius: 30,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    QwAssetIcon(
                      asset: QwAssets.removeAds,
                      label: l10n.premiumTitle,
                      size: 58,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.premiumTitle,
                            style: const TextStyle(
                              color: QwColors.ink,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            preview ? l10n.premiumActive : l10n.premiumInactive,
                            style: TextStyle(
                              color: preview ? QwColors.primary : QwColors.muted,
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  l10n.premiumBody,
                  style: const TextStyle(
                    color: QwColors.muted,
                    fontSize: 14,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                _Perk(icon: Icons.auto_awesome_rounded, label: l10n.premiumPerkRecap),
                _Perk(
                  icon: Icons.pets_rounded,
                  label: l10n.premiumPerkCharacters,
                ),
                _Perk(
                  icon: Icons.notifications_active_rounded,
                  label: l10n.premiumPerkReminders,
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    key: const ValueKey('premium-preview-toggle'),
                    onPressed: () => store.setPremiumPreview(!preview),
                    style: FilledButton.styleFrom(
                      backgroundColor: QwColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      preview
                          ? l10n.premiumDisablePreview
                          : l10n.premiumEnablePreview,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, color: QwColors.primary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: QwColors.ink,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
