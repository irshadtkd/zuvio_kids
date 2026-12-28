import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/router/app_router.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/fitted_tiles.dart';
import 'package:zuvio_kids/core/widgets/kid_answer_reaction.dart';
import 'package:zuvio_kids/core/widgets/kid_screen_scaler.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/screens/adventure_game_screen.dart';
import 'package:zuvio_kids/features/adventure/presentation/screens/adventure_map_screen.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_memory_card.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_result_view.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_stop_button.dart';

const _sizes = {
  'small phone': Size(360, 640),
  'phone': Size(390, 844),
  'iPad upright': Size(768, 1024),
  'iPad sideways': Size(1024, 768),
};

void _useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget _app(Widget home, ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) => KidScreenScaler(child: child!),
      home: home,
    ),
  );
}

Future<void> _playQuiz(WidgetTester tester, ProviderContainer container) async {
  final rounds =
      container.read(adventureQuizNotifierProvider).questions.length;
  for (var i = 0; i < rounds; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 2));
    final state = container.read(adventureQuizNotifierProvider);
    expect(state.index, i);

    await tester.tap(
      find.byType(KidAnswerReaction).at(state.question.answerIndex),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
  }
}

Future<void> _playPairs(
  WidgetTester tester,
  ProviderContainer container,
) async {
  await tester.pump(const Duration(seconds: 2));
  final deck = container.read(adventureMemoryNotifierProvider).deck;
  for (final animal in deck.toSet()) {
    for (final card in [deck.indexOf(animal), deck.lastIndexOf(animal)]) {
      await tester.tap(find.byType(AdventureMemoryCard).at(card));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    }
  }
  await tester.pump(const Duration(seconds: 2));
  await tester.pump();
}

void main() {
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    KidSoundService.instance.setMuted(true);
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final stop in AdventurePath.stops) {
      testWidgets(
          'step ${stop.number} (${stop.activity.name}) can be finished '
          'on a $name', (tester) async {
        _useScreen(tester, size);
        container.read(adventureSessionProvider.notifier).start(stop);
        await tester
            .pumpWidget(_app(const AdventureGameScreen(), container));
        await tester.pump();
        expect(find.byType(FittedTiles), findsOneWidget);

        if (stop.activity == AdventureActivity.memory) {
          await _playPairs(tester, container);
        } else {
          await _playQuiz(tester, container);
        }

        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(AdventureResultView), findsOneWidget);
        expect(
          container.read(adventureProgressNotifierProvider).value,
          {stop.number: 3},
        );
        expect(tester.takeException(), isNull);

        // Let the confetti finish
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }

    testWidgets('the path opens steps one by one on a $name', (tester) async {
      _useScreen(tester, size);
      SharedPreferences.setMockInitialValues({
        CommonKeys.prefAdventureStars: ['1:3'],
      });
      await tester.pumpWidget(_app(const AdventureMapScreen(), container));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      Finder stopNumber(int number) => find.byWidgetPredicate(
            (widget) =>
                widget is AdventureStopButton && widget.stop.number == number,
          );

      await tester.tap(stopNumber(3));
      await tester.pumpAndSettle();
      expect(find.byType(AdventureGameScreen), findsNothing);

      await tester.tap(stopNumber(2));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(AdventureGameScreen), findsOneWidget);
      expect(container.read(adventureSessionProvider).stop.number, 2);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
