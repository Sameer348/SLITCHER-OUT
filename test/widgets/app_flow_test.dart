import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:slither_out/app.dart';
import 'package:slither_out/game/rendering/game_board.dart';
import 'package:slither_out/game/widgets/grid_widget.dart';

Future<void> _pumpFor(WidgetTester t, Duration d) async {
  final end = t.binding.clock.now().add(d);
  while (t.binding.clock.now().isBefore(end)) {
    await t.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _boot(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const SlitherOutApp());
  // Level JSON loads through the real asset bundle (real async I/O), while
  // the splash's minimum display time runs on the fake clock.
  for (var i = 0; i < 100 && find.text('Play').evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
  await _pumpFor(tester, const Duration(milliseconds: 600));
}

Future<void> _tapCell(WidgetTester tester, int x, int y, int w, int h) async {
  final board = find.byType(GameBoard);
  final box = tester.renderObject<RenderBox>(board);
  final layout = BoardLayout(box.size, w, h, padding: 22);
  await tester.tapAt(box.localToGlobal(layout.cellCenter(x, y)));
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    // Each test boots the app from scratch: drop cached asset futures that
    // belong to the previous test's fake-async zone.
    rootBundle.clear();
  });

  testWidgets('splash → home → play level 1 → win → next level', (
    tester,
  ) async {
    await _boot(tester);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Current level: 1'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await _pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.text('Level 1'), findsOneWidget);

    // Level 1: the pink snake (head at 2,2) is blocked until the green one leaves.
    await _tapCell(tester, 3, 2, 4, 5);
    await _pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.text('Next Level'), findsNothing);
    await _tapCell(tester, 1, 3, 4, 5);
    await _pumpFor(tester, const Duration(milliseconds: 1200));
    await _tapCell(tester, 3, 2, 4, 5);
    await _pumpFor(tester, const Duration(milliseconds: 2500));

    expect(find.text('Next Level'), findsOneWidget);
    expect(find.text('Great job!'), findsOneWidget); // one bump = 2 stars

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('progress.unlocked'), 2);

    await tester.tap(find.text('Next Level'));
    await _pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.text('Level 2'), findsOneWidget);
  });

  testWidgets('pause menu, settings and level list open and close', (
    tester,
  ) async {
    await _boot(tester);

    await tester.tap(find.text('Levels'));
    await _pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.textContaining('Beginner', findRichText: true), findsOneWidget);
    expect(find.bySemanticsLabel('Level 2, locked'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await _pumpFor(tester, const Duration(milliseconds: 600));

    await tester.tap(find.text('Settings'));
    await _pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.text('Audio & feel'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await _pumpFor(tester, const Duration(milliseconds: 600));

    await tester.tap(find.text('Play'));
    await _pumpFor(tester, const Duration(milliseconds: 600));
    await tester.tap(find.bySemanticsLabel('Pause'));
    await _pumpFor(tester, const Duration(milliseconds: 400));
    expect(find.text('Paused'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await _pumpFor(tester, const Duration(milliseconds: 400));
    expect(find.text('Paused'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Pause'));
    await _pumpFor(tester, const Duration(milliseconds: 400));
    await tester.tap(find.text('Home'));
    await _pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.text('Play'), findsOneWidget);
  });
}
