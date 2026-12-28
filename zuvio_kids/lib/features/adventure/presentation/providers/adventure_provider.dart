import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/adventure/data/datasources/adventure_local_datasource.dart';
import 'package:zuvio_kids/features/adventure/data/repositories/adventure_repository_impl.dart';
import 'package:zuvio_kids/features/adventure/domain/repositories/adventure_repository.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_memory_notifier.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_progress_notifier.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_quiz_notifier.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_session.dart';
import 'package:zuvio_kids/features/adventure/presentation/providers/adventure_session_notifier.dart';

final adventureRepositoryProvider = Provider<AdventureRepository>(
  (ref) => const AdventureRepositoryImpl(AdventureLocalDataSource()),
);

/// Stars won at each finished step, by step number.
final adventureProgressNotifierProvider =
    AsyncNotifierProvider<AdventureProgressNotifier, Map<int, int>>(
  AdventureProgressNotifier.new,
);

/// The step being played.
final adventureSessionProvider =
    NotifierProvider<AdventureSessionNotifier, AdventureSession>(
  AdventureSessionNotifier.new,
);

/// The current picture quiz.
final adventureQuizNotifierProvider =
    NotifierProvider.autoDispose<AdventureQuizNotifier, AdventureQuizState>(
  AdventureQuizNotifier.new,
);

/// The current matching pairs game.
final adventureMemoryNotifierProvider =
    NotifierProvider.autoDispose<AdventureMemoryNotifier, AdventureMemoryState>(
  AdventureMemoryNotifier.new,
);
