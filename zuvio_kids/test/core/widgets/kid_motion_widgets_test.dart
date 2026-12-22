import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuvio_kids/core/theme/app_theme.dart';
import 'package:zuvio_kids/core/theme/app_theme_mode.dart';
import 'package:zuvio_kids/core/theme/app_theme_palette.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/animated_kid_background.dart';
import 'package:zuvio_kids/core/widgets/kid_answer_reaction.dart';
import 'package:zuvio_kids/core/widgets/kid_play_card.dart';
import 'package:zuvio_kids/core/widgets/kid_progress_trail.dart';
import 'package:zuvio_kids/core/widgets/kid_touch_sparkles.dart';

Widget _app(Widget child, {AppThemeMode mode = AppThemeMode.sunnySky}) {
  return MaterialApp(
    theme: AppTheme.buildTheme(mode),
    home: Scaffold(body: child),
  );
}

void main() {
  setUp(() => KidSoundService.instance.setMuted(true));

  for (final mode in AppThemeMode.values) {
    testWidgets('${mode.name} has a palette and paints its scenery',
        (tester) async {
      expect(AppThemePalette.fromMode(mode).mode, mode);

      await tester.pumpWidget(
        _app(
          const AnimatedKidBackground(child: Center(child: Text('content'))),
          mode: mode,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('content'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('touch sparkles do not block taps', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      _app(
        KidTouchSparkles(
          child: Center(
            child: ElevatedButton(
              onPressed: () => taps++,
              child: const Text('tap'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('tap'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('tap'));
    await tester.pumpAndSettle();

    expect(taps, 2);
  });

  testWidgets('KidPlayCard passes taps through only when unlocked',
      (tester) async {
    var taps = 0;
    Widget card({required bool isLocked}) => _app(
          Center(
            child: KidPlayCard(
              index: 0,
              isLocked: isLocked,
              isCompleted: false,
              child: GestureDetector(
                onTap: isLocked ? null : () => taps++,
                child: const ColoredBox(
                  color: Colors.white,
                  child: SizedBox(width: 100, height: 100),
                ),
              ),
            ),
          ),
        );

    await tester.pumpWidget(card(isLocked: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(KidPlayCard));
    await tester.pumpAndSettle();
    expect(taps, 0);

    await tester.pumpWidget(card(isLocked: false));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(KidPlayCard));
    await tester.pumpAndSettle();
    expect(taps, 1);
  });

  testWidgets('KidAnswerReaction settles after right and wrong answers',
      (tester) async {
    for (final result in [null, false, true]) {
      await tester.pumpWidget(
        _app(KidAnswerReaction(result: result, child: const Text('7'))),
      );
      await tester.pumpAndSettle();
      expect(find.text('7'), findsOneWidget);
    }
  });

  testWidgets('KidProgressTrail fits a narrow screen', (tester) async {
    await tester.pumpWidget(
      _app(
        const Center(
          child: SizedBox(
            width: 200,
            child: KidProgressTrail(total: 10, currentIndex: 4),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
