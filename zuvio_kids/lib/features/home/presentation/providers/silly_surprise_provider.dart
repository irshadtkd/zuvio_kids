import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/home/data/datasources/silly_surprise_data.dart';
import 'package:zuvio_kids/features/home/presentation/providers/silly_surprise_notifier.dart';

final sillySurpriseDataProvider =
    Provider<SillySurpriseData>((ref) => SillySurpriseData());

/// The surprise being acted out on Home, or null while everyone is quiet.
final sillySurpriseNotifierProvider =
    NotifierProvider<SillySurpriseNotifier, SillyShow?>(
  SillySurpriseNotifier.new,
);
