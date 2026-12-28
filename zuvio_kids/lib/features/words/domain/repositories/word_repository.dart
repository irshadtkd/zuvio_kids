import 'package:fpdart/fpdart.dart';
import 'package:zuvio_kids/core/errors/failure.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';

/// Stores the stars a child won in the word topics.
/// Layer: Domain
abstract interface class WordRepository {
  Future<Either<Failure, Map<WordTopic, int>>> getStars();

  Future<Either<Failure, void>> saveStars(Map<WordTopic, int> starsByTopic);

  /// Forgets every finished topic (called on logout).
  Future<Either<Failure, void>> clear();
}
