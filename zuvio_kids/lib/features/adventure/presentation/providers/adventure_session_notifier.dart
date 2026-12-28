import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/core/providers/star_points_provider.dart';
import 'package:zuvio_kids/features/adventure/domain/entities/adventure_stop.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_provider.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_session.dart';

/// Starts a step of the path and gives its rewards.
/// Layer: Presentation
class AdventureSessionNotifier extends Notifier<AdventureSession> {
  /// Star points given for finishing a step.
  static const int pointsPerStop = 5;

  @override
  AdventureSession build() => AdventureSession(stop: AdventurePath.stops.first);

  void start(AdventureStop stop) =>
      state = AdventureSession(stop: stop, attempt: state.attempt + 1);

  /// Ends the game with one to three [stars] and saves them.
  Future<void> finish(int stars) async {
    if (state.isFinished) return;
    final stop = state.stop;
    state = AdventureSession(
      stop: stop,
      attempt: state.attempt,
      earnedStars: stars,
    );
    await ref
        .read(adventureProgressNotifierProvider.notifier)
        .record(stop.number, stars);
    // Points still loading would be counted as zero
    await ref.read(starPointsNotifierProvider.future);
    await ref
        .read(starPointsNotifierProvider.notifier)
        .awardPoints(pointsPerStop);
  }
}
