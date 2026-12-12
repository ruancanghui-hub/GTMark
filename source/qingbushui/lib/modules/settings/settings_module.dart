import 'package:flutter_modular/flutter_modular.dart';

import '../insights/insights_tab.dart';
import '../me/me_tab.dart';

class SettingsModule extends Module {
  @override
  void routes(r) {
    r.child('/', child: (_) => const MeTab());
    r.child('/tips', child: (_) => const InsightsTab());
  }
}
