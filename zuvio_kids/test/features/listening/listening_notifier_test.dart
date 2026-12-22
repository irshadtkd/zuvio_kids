import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/core/providers/star_points_provider.dart';
import 'package:zuvio_kids/features/listening/data/datasources/listening_question_data.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_notifier.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> createContainer({
    Map<String, Object> saved = const {},
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container.read(starPointsNotifierProvider.future);
    return container;
  }

  Future<void> finishGame(ProviderContainer container) async {
    final game = container.read(listeningNotifierProvider.notifier);
    final rounds = container.read(listeningNotifierProvider).questions.length;
    for (var i = 0; i < rounds; i++) {
      await game.next();
    }
  }

  test('remembers wrong picks until the right one is found', () async {
    final container = await createContainer();
    final game = container.read(listeningNotifierProvider.notifier);
    final question = container.read(listeningNotifierProvider).question;
    final wrong = question.options.firstWhere((o) => o != question.answer);

    expect(game.pick(wrong), isFalse);
    expect(container.read(listeningNotifierProvider).wrongPicks, {wrong});

    expect(game.pick(question.answer), isTrue);
    expect(container.read(listeningNotifierProvider).isAnswered, isTrue);
    expect(game.pick(wrong), isNull);
  });

  test('finishing a game gives stars and one new sticker', () async {
    final container = await createContainer();

    await finishGame(container);

    final state = container.read(listeningNotifierProvider);
    final firstSticker = ListeningQuestionData.animalIds.first;
    expect(state.isFinished, isTrue);
    expect(state.newStickerId, firstSticker);
    expect(
      container.read(starPointsNotifierProvider).value,
      ListeningNotifier.starsPerGame,
    );

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList(CommonKeys.prefStickers), [firstSticker]);
  });

  test('a full album gives no new sticker', () async {
    final container = await createContainer(
      saved: {CommonKeys.prefStickers: ListeningQuestionData.animalIds},
    );

    await finishGame(container);

    final state = container.read(listeningNotifierProvider);
    expect(state.isFinished, isTrue);
    expect(state.newStickerId, isNull);
  });

  test('clearing removes every sticker', () async {
    final container = await createContainer(
      saved: {
        CommonKeys.prefStickers: ['cat'],
      },
    );
    expect(await container.read(stickersNotifierProvider.future), ['cat']);

    await container.read(stickersNotifierProvider.notifier).clear();

    expect(container.read(stickersNotifierProvider).value, isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(CommonKeys.prefStickers), isFalse);
  });
}
