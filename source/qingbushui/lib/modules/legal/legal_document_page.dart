import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../core/hydration/hydration_store.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/qw_screen_shell.dart';
import 'legal_asset_paths.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = HydrationStore.of().locale;
    return _LegalMarkdownPage(
      title: l10n.privacyPolicy,
      assetPath: LegalAssetPaths.privacyPath(locale),
      loadErrorMessage: l10n.legalMdLoadError,
    );
  }
}

class TermsOfServicePage extends StatelessWidget {
  const TermsOfServicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = HydrationStore.of().locale;
    return _LegalMarkdownPage(
      title: l10n.termsOfService,
      assetPath: LegalAssetPaths.termsPath(locale),
      loadErrorMessage: l10n.legalMdLoadError,
    );
  }
}

class _LegalMarkdownPage extends StatefulWidget {
  const _LegalMarkdownPage({
    required this.title,
    required this.assetPath,
    required this.loadErrorMessage,
  });

  final String title;
  final String assetPath;
  final String loadErrorMessage;

  @override
  State<_LegalMarkdownPage> createState() => _LegalMarkdownPageState();
}

class _LegalMarkdownPageState extends State<_LegalMarkdownPage> {
  late Future<String> _load;

  @override
  void initState() {
    super.initState();
    _load = rootBundle.loadString(widget.assetPath);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sheet = MarkdownStyleSheet.fromTheme(theme).copyWith(
      blockSpacing: 12,
      h1: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
      h2: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      h3: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      p: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
      listBullet: theme.textTheme.bodyLarge,
      a: theme.textTheme.bodyLarge?.copyWith(
        color: theme.colorScheme.primary,
        decoration: TextDecoration.underline,
      ),
    );

    return Scaffold(
      body: QwScreenShell(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              child: Row(
                children: [
                  Material(
                    color: Colors.white.withValues(alpha: 0.36),
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => Modular.to.pop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: FutureBuilder<String>(
                  future: _load,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError || snapshot.data == null) {
                      return Text(widget.loadErrorMessage);
                    }
                    return Markdown(
                      data: snapshot.data!,
                      styleSheet: sheet,
                      selectable: true,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
