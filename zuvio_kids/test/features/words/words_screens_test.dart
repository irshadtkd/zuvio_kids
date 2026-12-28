import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/router/app_router.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_answer_reaction.dart';
import 'package:zuvio_kids/core/widgets/kid_button.dart';
import 'package:zuvio_kids/core/widgets/kid_screen_scaler.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson.dart';
import 'package:zuvio_kids/features/words/presentation/providers/words_provider.dart';
import 'package:zuvio_kids/features/words/presentation/screens/word_lesson_screen.dart';
import 'package:zuvio_kids/features/words/presentation/screens/words_hub_screen.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_card.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_result_view.dart';
import 'package:zuvio_kids/features/words/presentation/widgets/word_topic_card.dart';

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

void main() {
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    KidSoundService.instance.setMuted(true);
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  WordLesson lesson() => container.read(wordLessonNotifierProvider);

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('a lesson can be played to the end on a $name',
        (tester) async {
      _useScreen(tester, size);
      container
          .read(wordLessonNotifierProvider.notifier)
          .start(WordTopic.vehicles);
      await tester.pumpWidget(_app(const WordLessonScreen(), container));
      await tester.pump(const Duration(seconds: 1));

      // Meet every word
      for (var i = 0; i < lesson().words.length; i++) {
        expect(lesson().wordIndex, i);
        expect(find.text(lesson().word.label), findsOneWidget);
        await tester.tap(find.byType(WordCard));
        await tester.pump(const Duration(seconds: 2));
        await tester.tap(find.byType(KidButton));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
      }

      // Find the words
      expect(lesson().stage, WordStage.find);
      for (var round = 0; round < lesson().questions.length; round++) {
        await tester.pump(const Duration(seconds: 2));
        expect(lesson().round, round);
        await tester.tap(
          find.byType(KidAnswerReaction).at(lesson().question.answerIndex),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      }

      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(WordResultView), findsOneWidget);
      expect(
        container.read(wordProgressNotifierProvider).value,
        {WordTopic.vehicles: 3},
      );
      expect(tester.takeException(), isNull);

      // Let the confetti finish
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    for (final world in WordWorld.values) {
      testWidgets('the ${world.name} topics open on a $name', (tester) async {
        _useScreen(tester, size);
        await tester.pumpWidget(_app(WordsHubScreen(world: world), container));
        await tester.pumpAndSettle();
        expect(find.byType(WordTopicCard), findsNWidgets(3));
        expect(tester.takeException(), isNull);

        await tester.tap(find.byType(WordTopicCard).first);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.byType(WordLessonScreen), findsOneWidget);
        expect(lesson().topic, WordTopic.of(world).first);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  }

  test('a wrong pick counts once and does not end the round', () {
    final notifier = container.read(wordLessonNotifierProvider.notifier)
      ..start(WordTopic.fruits);
    final wrong = 1 - lesson().question.answerIndex;

    expect(notifier.pick(wrong), isFalse);
    expect(notifier.pick(wrong), isNull);
    expect(lesson().mistakes, 1);
    expect(lesson().isAnswered, isFalse);
    expect(notifier.pick(lesson().question.answerIndex), isTrue);
  });

  test('stars are saved, never go down, and can be cleared', () async {
    final notifier = container.read(wordProgressNotifierProvider.notifier);
    await notifier.record(WordTopic.body, 3);
    await notifier.record(WordTopic.body, 1);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(CommonKeys.prefWordStars), ['body:3']);

    await notifier.clear();
    expect(prefs.getStringList(CommonKeys.prefWordStars), isNull);
    expect(container.read(wordProgressNotifierProvider).value, isEmpty);
  });
}
