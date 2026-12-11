import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:slither_out/app.dart';

/// Every main screen must lay out without overflow from a small iPhone up
/// to a large iPad, with larger accessibility text.
void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'progress.unlocked': 100});
    rootBundle.clear();
  });

  const sizes = {
    'iPhone SE (1st gen)': Size(320, 568),
    'iPhone 16': Size(393, 852),
    'iPhone 16 Pro Max': Size(440, 956),
    'iPad Pro 13"': Size(1032, 1376),
  };

  for (final entry in sizes.entries) {
    testWidgets('screens fit on ${entry.key}', (tester) async {
      tester.view.physicalSize = entry.value * 3;
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      await tester.pumpWidget(const SlitherOutApp());
      for (var i = 0; i < 100 && find.text('Levels').evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump(const Duration(milliseconds: 600));

      Future<void> visit(String button) async {
        await tester.tap(find.text(button));
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(tester.takeException(), isNull, reason: '$button on ${entry.key}');
        await tester.tap(find.bySemanticsLabel('Back').first);
        for (var i = 0; i < 8; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await visit('Levels');
      await visit('Settings');

      // Open the biggest expert level from the level list.
      await tester.tap(find.text('Levels'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.scrollUntilVisible(find.bySemanticsLabel('Level 100'), 400,
          scrollable: find.byType(Scrollable).first);
      await tester.tap(find.bySemanticsLabel('Level 100'));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Level 100'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
