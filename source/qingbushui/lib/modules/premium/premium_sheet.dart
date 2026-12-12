import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../app/qing_theme.dart';
import '../../core/hydration/hydration_store.dart';
import '../../core/purchases/premium_sync.dart';
import '../../core/purchases/purchase_gateway.dart';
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

class PremiumSheet extends StatefulWidget {
  const PremiumSheet({super.key});

  @override
  State<PremiumSheet> createState() => _PremiumSheetState();
}

class _PremiumSheetState extends State<PremiumSheet> {
  bool _busy = false;
  ProductOffer? _offer;

  @override
  void initState() {
    super.initState();
    _loadOffer();
  }

  Future<void> _loadOffer() async {
    final offer = await PremiumSync.loadOffer();
    if (!mounted) return;
    setState(() => _offer = offer);
  }

  Future<void> _purchase() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final outcome = await PremiumSync.purchaseLifetime();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_toastFor(outcome, l10n, restore: false))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restore() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context);
    try {
      final outcome = await PremiumSync.restoreLifetime();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_toastFor(outcome, l10n, restore: true))),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _toastFor(
    PurchaseOutcome outcome,
    AppLocalizations l10n, {
    required bool restore,
  }) {
    return switch (outcome) {
      PurchaseOutcome.success =>
        restore ? l10n.premiumRestoreSuccess : l10n.premiumPurchaseSuccess,
      PurchaseOutcome.canceled => l10n.premiumPurchaseCanceled,
      PurchaseOutcome.unavailable => l10n.premiumStoreUnavailable,
      PurchaseOutcome.error => l10n.premiumPurchaseError,
    };
  }

  @override
  Widget build(BuildContext context) {
    final store = HydrationStore.of();
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final premium = store.isPremium;
        final bottom = MediaQuery.paddingOf(context).bottom;
        final price = _offer?.priceLabel;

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
                            premium
                                ? l10n.premiumUnlockedStatus
                                : l10n.premiumInactive,
                            style: TextStyle(
                              color:
                                  premium ? QwColors.primary : QwColors.muted,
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
                _Perk(
                  icon: Icons.auto_awesome_rounded,
                  label: l10n.premiumPerkRecap,
                ),
                _Perk(
                  icon: Icons.pets_rounded,
                  label: l10n.premiumPerkCharacters,
                ),
                _Perk(
                  icon: Icons.notifications_active_rounded,
                  label: l10n.premiumPerkReminders,
                ),
                const SizedBox(height: 18),
                if (!store.premiumUnlocked) ...[
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      key: const ValueKey('premium-purchase-button'),
                      onPressed: _busy ? null : _purchase,
                      style: FilledButton.styleFrom(
                        backgroundColor: QwColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        price == null
                            ? l10n.premiumBuyLifetime
                            : l10n.premiumBuyLifetimePrice(price),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      key: const ValueKey('premium-restore-button'),
                      onPressed: _busy ? null : _restore,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: QwColors.primaryDeep,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      child: Text(
                        l10n.premiumRestore,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
                if (kDebugMode) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      key: const ValueKey('premium-preview-toggle'),
                      onPressed: _busy
                          ? null
                          : () => store.setPremiumPreview(!store.premiumPreview),
                      child: Text(
                        store.premiumPreview
                            ? l10n.premiumDisablePreview
                            : l10n.premiumEnablePreview,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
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
