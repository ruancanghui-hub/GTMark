import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'l10n_test_harness.dart';
import 'package:qingbushui/shared/assets/qw_assets.dart';
import 'package:qingbushui/modules/insights/insights_tab.dart';

void main() {
  testWidgets('insight cards generate distinct covers per article', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      l10nTestApp(Scaffold(body: InsightsTab(onNavTap: (_) {}))),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('insight-cover-avoidMistakes')),
      findsOneWidget,
    );
    expect(_assetImage(QwAssets.insightAvoidMistakes), findsOneWidget);
    expect(
      find.byKey(const ValueKey('insight-cover-bestTimes')),
      findsOneWidget,
    );
    expect(_assetImage(QwAssets.insightBestTimes), findsOneWidget);
    await tester.drag(find.byType(ListView).at(1), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('insight-cover-replaceBeverages')),
      findsOneWidget,
    );
    expect(_assetImage(QwAssets.insightReplaceBeverages), findsOneWidget);
    await tester.drag(find.byType(ListView).at(1), const Offset(-220, 0));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('insight-cover-exerciseHydration')),
      findsOneWidget,
    );
    expect(_assetImage(QwAssets.insightExerciseHydration), findsOneWidget);
  });

  testWidgets('insight cards open readable details', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      l10nTestApp(Scaffold(body: InsightsTab(onNavTap: (_) {}))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Best Times to Drink Water'));
    await tester.pumpAndSettle();

    expect(find.text('Best Times to Drink Water'), findsWidgets);
    expect(_assetImage(QwAssets.insightBestTimes), findsWidgets);
    expect(find.text('Key takeaways'), findsOneWidget);
    expect(find.textContaining('Start with water after waking'), findsWidgets);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sources:'), findsOneWidget);
  });
}

Finder _assetImage(String asset) {
  return find.byWidgetPredicate((widget) {
    final image = widget is Image ? widget.image : null;
    return image is AssetImage && image.assetName == asset;
  });
}
