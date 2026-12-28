import 'package:fpdart/fpdart.dart';
import 'package:zuvio_kids/core/errors/failure.dart';
import 'package:zuvio_kids/core/utils/app_logger.dart';
import 'package:zuvio_kids/features/adventure/data/datasources/adventure_local_datasource.dart';
import 'package:zuvio_kids/features/adventure/domain/repositories/adventure_repository.dart';

/// Layer: Data
class AdventureRepositoryImpl implements AdventureRepository {
  const AdventureRepositoryImpl(this._localDataSource);

  final AdventureLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, Map<int, int>>> getStars() =>
      _guard('getStars', _localDataSource.getStars);

  @override
  Future<Either<Failure, void>> saveStars(Map<int, int> starsByStop) => _guard(
        'saveStars',
        () => _localDataSource.saveStars(starsByStop),
      );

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
      AppLogger.error('AdventureRepositoryImpl: $action failed', e, st);
      return left(CacheFailure(message: e.toString()));
    }
  }
}
