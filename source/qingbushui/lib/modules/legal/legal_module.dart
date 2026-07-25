import 'package:flutter_modular/flutter_modular.dart';

import 'legal_document_page.dart';

class LegalModule extends Module {
  @override
  void routes(RouteManager r) {
    r.child('/', child: (_) => const PrivacyPolicyPage());
    r.child('/terms', child: (_) => const TermsOfServicePage());
  }
}
