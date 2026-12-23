import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuvio_kids/core/constants/common_keys.dart';
import 'package:zuvio_kids/features/listening/data/datasources/listening_question_data.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';

void main() {
  const optionCounts = {
    CommonKeys.idClassPreKg: 2,
    CommonKeys.idClassLkg: 3,
    CommonKeys.idClassUkg: 4,
  };

  for (final MapEntry(key: studentClass, value: optionCount)
      in optionCounts.entries) {
    test('$studentClass games are always playable', () {
      for (var seed = 0; seed < 200; seed++) {
        final game = ListeningQuestionData(random: Random(seed))
            .createGame(studentClass);

        expect(game, hasLength(6));
        expect(game.first.activity, ListeningActivity.find);
        expect(
          game.map((q) => q.activity).toSet(),
          ListeningActivity.values.toSet(),
        );

        for (final question in game) {
          expect(question.prompt, isNotEmpty);
          expect(question.prompt, isNot(contains('a elephant')));
          if (question.activity == ListeningActivity.repeat) {
            expect(question.options, isEmpty);
            continue;
          }
          expect(question.options, hasLength(optionCount));
          expect(question.options.toSet(), hasLength(optionCount));
          expect(question.options, contains(question.answer));
          expect(
            question.countedAnimalId != null,
            question.activity == ListeningActivity.count,
          );
        }
      }
    });
  }
}
