import 'package:fpdart/fpdart.dart';
import 'package:zuvio_kids/core/errors/failure.dart';
import 'package:zuvio_kids/core/utils/app_logger.dart';
import 'package:zuvio_kids/features/words/data/datasources/word_local_datasource.dart';
import 'package:zuvio_kids/features/words/domain/entities/word_topic.dart';
import 'package:zuvio_kids/features/words/domain/repositories/word_repository.dart';

/// Layer: Data
class WordRepositoryImpl implements WordRepository {
  const WordRepositoryImpl(this._localDataSource);

  final WordLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, Map<WordTopic, int>>> getStars() =>
      _guard('getStars', _localDataSource.getStars);

  @override
  Future<Either<Failure, void>> saveStars(Map<WordTopic, int> starsByTopic) =>
      _guard('saveStars', () => _localDataSource.saveStars(starsByTopic));

  @override
  Future<Either<Failure, void>> clear() =>
      _guard('clear', _localDataSource.clear);

  Future<Either<Failure, T>> _guard<T>(
    String action,
    Future<T> Function() run,
  ) async {
    try {
      return right(await run());
    } catch (e, st) {
      AppLogger.error('WordRepositoryImpl: $action failed', e, st);
      return left(CacheFailure(message: e.toString()));
    }
  }
}
