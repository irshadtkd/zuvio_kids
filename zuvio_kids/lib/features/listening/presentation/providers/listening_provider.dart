import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zuvio_kids/features/listening/data/datasources/sticker_local_datasource.dart';
import 'package:zuvio_kids/features/listening/data/repositories/sticker_repository_impl.dart';
import 'package:zuvio_kids/features/listening/domain/repositories/sticker_repository.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_notifier.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_state.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/stickers_notifier.dart';

final stickerRepositoryProvider = Provider<StickerRepository>(
  (ref) => const StickerRepositoryImpl(StickerLocalDataSource()),
);

/// Animal stickers the child has won.
final stickersNotifierProvider =
    AsyncNotifierProvider<StickersNotifier, List<String>>(StickersNotifier.new);

/// The current Listen & Play game.
final listeningNotifierProvider =
    NotifierProvider<ListeningNotifier, ListeningState>(ListeningNotifier.new);
