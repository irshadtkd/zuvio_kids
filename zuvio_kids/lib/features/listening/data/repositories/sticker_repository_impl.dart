import 'package:fpdart/fpdart.dart';
import 'package:zuvio_kids/core/errors/failure.dart';
import 'package:zuvio_kids/core/utils/app_logger.dart';
import 'package:zuvio_kids/features/listening/data/datasources/sticker_local_datasource.dart';
import 'package:zuvio_kids/features/listening/domain/repositories/sticker_repository.dart';

/// Layer: Data
class StickerRepositoryImpl implements StickerRepository {
  const StickerRepositoryImpl(this._localDataSource);

  final StickerLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, List<String>>> getStickers() =>
      _guard('getStickers', _localDataSource.getStickers);

  @override
  Future<Either<Failure, void>> saveStickers(List<String> animalIds) => _guard(
        'saveStickers',
        () => _localDataSource.saveStickers(animalIds),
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
      AppLogger.error('StickerRepositoryImpl: $action failed', e, st);
      return left(CacheFailure(message: e.toString()));
    }
  }
}
