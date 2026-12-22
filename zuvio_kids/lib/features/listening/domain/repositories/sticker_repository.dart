import 'package:fpdart/fpdart.dart';
import 'package:zuvio_kids/core/errors/failure.dart';

/// Stores the animal stickers a child has won.
/// Layer: Domain
abstract interface class StickerRepository {
  /// Animal ids of the stickers won so far, oldest first.
  Future<Either<Failure, List<String>>> getStickers();

  Future<Either<Failure, void>> saveStickers(List<String> animalIds);

  /// Removes every sticker (called on logout).
  Future<Either<Failure, void>> clear();
}
