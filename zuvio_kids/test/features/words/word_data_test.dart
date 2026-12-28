import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuvio_kids/features/words/data/datasources/word_data.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';

void main() {
  test('every world has topics', () {
    for (final world in WordWorld.values) {
      expect(WordTopic.of(world), hasLength(3));
    }
  });

  for (final topic in WordTopic.values) {
    test('${topic.name} has eight different words and pictures', () {
      final words = WordData.wordsOf(topic);
      expect(words, hasLength(8));
      expect(words.map((word) => word.name).toSet(), hasLength(8));
      expect(words.map((word) => word.picture).toSet(), hasLength(8));

      for (final word in words) {
        // The child hears the word it sees
        expect(word.line.toLowerCase(), contains(word.name));
        expect(word.label.toLowerCase(), word.name);
      }
    });

    test('${topic.name} questions are fair and get harder', () {
      for (var seed = 0; seed < 50; seed++) {
        final questions =
            WordData(random: Random(seed)).createQuestions(topic);

        expect(
          questions.map((question) => question.options.length),
          WordData.optionCounts,
        );
        // Never the same word twice in a lesson, or in one question
        expect(
          questions.map((question) => question.answer).toSet(),
          hasLength(questions.length),
        );
        for (final question in questions) {
          expect(
            question.options.toSet(),
            hasLength(question.options.length),
          );
        }
      }
    });
  }
}
