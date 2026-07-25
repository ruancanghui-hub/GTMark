import '../../l10n/app_locale.dart';

/// Bundled legal markdown paths (synced with docs/legal/ for GitHub Pages).
abstract final class LegalAssetPaths {
  static const privacyZh = 'assets/legal/privacy-zh.md';
  static const privacyEn = 'assets/legal/privacy-en.md';
  static const termsZh = 'assets/legal/terms-zh.md';
  static const termsEn = 'assets/legal/terms-en.md';

  static String privacyPath(AppLocale locale) =>
      locale == AppLocale.zh ? privacyZh : privacyEn;

  static String termsPath(AppLocale locale) =>
      locale == AppLocale.zh ? termsZh : termsEn;
}
