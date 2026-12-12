import 'package:flutter_modular/flutter_modular.dart';

import 'health_settings_page.dart';

class HealthModule extends Module {
  @override
  void routes(r) {
    r.child('/', child: (_) => const HealthSettingsPage());
  }
}
