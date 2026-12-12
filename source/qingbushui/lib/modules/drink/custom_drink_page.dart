import 'package:flutter/material.dart';
import 'package:flutter_modular/flutter_modular.dart';

import '../../app/qing_theme.dart';
import '../../core/hydration/hydration_store.dart';
import '../../core/hydration/volume_format.dart';
import '../../l10n/app_localizations.dart';
import '../../shared/widgets/qw_screen_shell.dart';

class CustomDrinkPage extends StatefulWidget {
  const CustomDrinkPage({super.key});

  @override
  State<CustomDrinkPage> createState() => _CustomDrinkPageState();
}

class _CustomDrinkPageState extends State<CustomDrinkPage> {
  final _nameController = TextEditingController();
  double _oz = 8;
  int _color = 0xFF26A69A;
  bool _saving = false;

  static const _palette = <int>[
    0xFF26A69A,
    0xFF1E88E5,
    0xFF7E57C2,
    0xFFEF5350,
    0xFFFFA726,
    0xFF66BB6A,
  ];

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.customDrinkNameRequired)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final drink = await HydrationStore.of().addCustomDrink(
        name: name,
        defaultOz: _oz,
        fillColor: _color,
      );
      if (!mounted) return;
      Modular.to.pop(drink);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = HydrationStore.of();
    final unit = store.unit;

    return Scaffold(
      body: QwScreenShell(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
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
                      l10n.createCustomDrink,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.94),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.customDrinkName,
                          style: const TextStyle(
                            color: QwColors.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          key: const ValueKey('custom-drink-name'),
                          controller: _nameController,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            hintText: l10n.customDrinkNameHint,
                            filled: true,
                            fillColor: QwColors.surfaceBlue.withValues(
                              alpha: 0.45,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          l10n.defaultAmount,
                          style: const TextStyle(
                            color: QwColors.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          VolumeFormat.display(
                            VolumeFormat.mlFromOz(_oz),
                            unit,
                          ),
                          style: const TextStyle(
                            color: QwColors.primary,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                        Slider(
                          key: const ValueKey('custom-drink-oz'),
                          value: _oz,
                          min: 1,
                          max: 32,
                          divisions: 31,
                          activeColor: QwColors.primary,
                          onChanged: (v) => setState(() => _oz = v),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          l10n.customDrinkColor,
                          style: const TextStyle(
                            color: QwColors.ink,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (final color in _palette)
                              GestureDetector(
                                onTap: () => setState(() => _color = color),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 160),
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Color(color),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: _color == color
                                          ? QwColors.ink
                                          : Colors.white,
                                      width: _color == color ? 2.5 : 1,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    key: const ValueKey('custom-drink-save'),
                    onPressed: _saving ? null : _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: QwColors.primary,
                      minimumSize: const Size.fromHeight(52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      l10n.saveCustomDrink,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
