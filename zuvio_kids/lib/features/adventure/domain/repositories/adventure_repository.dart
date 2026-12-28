import 'package:fpdart/fpdart.dart';
import 'package:zuvio_kids/core/errors/failure.dart';

/// Stores how far a child has walked along the Adventure Path.
/// Layer: Domain
abstract interface class AdventureRepository {
  /// Stars won at each finished step, by step number.
  Future<Either<Failure, Map<int, int>>> getStars();

  Future<Either<Failure, void>> saveStars(Map<int, int> starsByStop);

  /// Forgets every finished step (called on logout).
  Future<Either<Failure, void>> clear();
}
