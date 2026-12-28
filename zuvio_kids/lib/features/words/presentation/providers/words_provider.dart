import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/words/data/datasources/word_local_datasource.dart';
import 'package:zuvio_kids/features/words/data/repositories/word_repository_impl.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';
import 'package:zuvio_kids/features/words/domain/repositories/word_repository.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_lesson_notifier.dart';
import 'package:zuvio_kids/features/words/presentation/providers/word_progress_notifier.dart';

final wordRepositoryProvider = Provider<WordRepository>(
  (ref) => const WordRepositoryImpl(WordLocalDataSource()),
);

/// Stars won in each finished topic.
final wordProgressNotifierProvider =
    AsyncNotifierProvider<WordProgressNotifier, Map<WordTopic, int>>(
  WordProgressNotifier.new,
);

/// The lesson being played.
final wordLessonNotifierProvider =
    NotifierProvider<WordLessonNotifier, WordLesson>(WordLessonNotifier.new);
