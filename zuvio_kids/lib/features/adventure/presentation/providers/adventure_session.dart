import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';

/// Which step of the path is being played, and how it went.
/// Layer: Presentation
class AdventureSession {
  const AdventureSession({
    required this.stop,
    this.attempt = 0,
    this.earnedStars,
  });

  final AdventureStop stop;

  /// Goes up every time a game starts, so playing again gives a fresh one.
  final int attempt;

  /// Stars won, or null while the game is still going.
  final int? earnedStars;

  bool get isFinished => earnedStars != null;
}
