import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuvio_kids/features/adventure/data/datasources/adventure_question_data.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_question.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';

void _expectOneRightAnswer(AdventureStop stop, AdventureQuestion question) {
  final options = question.options;
  final answer = question.answer;

  switch (stop.activity) {
    case AdventureActivity.oddOneOut:
      expect(options.length, greaterThanOrEqualTo(3));
      expect(options.where((option) => option == answer), hasLength(1));
      final others = options.where((option) => option != answer);
      final areAllTheSame = others.toSet().length == 1;
      final areAllOtherKind =
          others.every((option) => option.kind != answer.kind);
      expect(areAllTheSame || areAllOtherKind, isTrue);
    case AdventureActivity.pattern:
      expect(options.toSet(), hasLength(options.length));
      expect(question.shown.length, greaterThanOrEqualTo(4));
      // The answer has to be something the child has already seen
      expect(question.shown, contains(answer));
    case AdventureActivity.firstLetter:
      expect(options.toSet(), hasLength(stop.chapter + 1));
      expect(answer.id, question.shown.single.id[0].toUpperCase());
    case AdventureActivity.whichHasMore:
      expect(options.map((option) => option.count).toSet(),
          hasLength(options.length));
      expect(answer.count, options.map((option) => option.count).reduce(max));
      expect(options.every((option) => option.count >= 1), isTrue);
    case AdventureActivity.memory:
      fail('Matching pairs has no questions');
  }
}

void main() {
  for (final stop in AdventurePath.stops) {
    test('step ${stop.number} (${stop.activity.name}) is always playable', () {
      for (var seed = 0; seed < 200; seed++) {
        final data = AdventureQuestionData(random: Random(seed));

        if (stop.activity == AdventureActivity.memory) {
          final deck = data.createDeck(stop);
          for (final animal in deck) {
            expect(deck.where((other) => other == animal), hasLength(2));
          }
          continue;
        }

        final rounds = data.createRounds(stop);
        expect(rounds, hasLength(AdventureQuestionData.roundsPerStop));
        for (final question in rounds) {
          expect(question.prompt, isNotEmpty);
          expect(question.explanation, isNotEmpty);
          _expectOneRightAnswer(stop, question);
        }
      }
    });
  }

  test('matching pairs get harder along the path', () {
    final deckSizes = [
      for (final stop in AdventurePath.stops)
        if (stop.activity == AdventureActivity.memory)
          AdventureQuestionData().createDeck(stop).length,
    ];
    expect(deckSizes, [6, 8, 12]);
  });
}
