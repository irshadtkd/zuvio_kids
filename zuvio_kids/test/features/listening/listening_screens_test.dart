import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_screen_scaler.dart';
import 'package:zuvio_kids/features/listening/domain/entities/listening_question.dart';
import 'package:zuvio_kids/features/listening/presentation/providers/listening_provider.dart';
import 'package:zuvio_kids/features/listening/presentation/screens/listening_game_screen.dart';
import 'package:zuvio_kids/features/listening/presentation/screens/sticker_album_screen.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_item_visual.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listening_result_view.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/sticker_tile.dart';

const _sizes = {
  'small phone': Size(360, 640),
  'phone': Size(390, 844),
  'iPad upright': Size(768, 1024),
  'iPad sideways': Size(1024, 768),
};

Widget _app(Widget home) {
  return ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => KidScreenScaler(child: child!),
      home: home,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    KidSoundService.instance.setMuted(true);
  });

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('a whole game can be played on a $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(const ListeningGameScreen()));
      await tester.pump();
      final container = ProviderScope.containerOf(
        tester.element(find.byType(ListeningGameScreen)),
      );

      final rounds = container.read(listeningNotifierProvider).questions.length;
      for (var i = 0; i < rounds; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(seconds: 1));
        final state = container.read(listeningNotifierProvider);
        expect(state.index, i);

        if (state.question.activity == ListeningActivity.repeat) {
          // Friend's turn, then the child's turn
          await tester.pump(const Duration(seconds: 2));
          await tester.pump(const Duration(seconds: 4));
        } else {
          final answer = find.byWidgetPredicate(
            (widget) =>
                widget is ListeningItemVisual &&
                widget.item == state.question.answer,
          );
          await tester.tap(answer.last);
        }
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        await tester.pump();
      }

      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(ListeningResultView), findsOneWidget);
      expect(find.byType(StickerTile), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Let the confetti finish
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpWidget(const SizedBox.shrink());
    });

    testWidgets('the sticker album fits a $name', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(_app(const StickerAlbumScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(StickerTile), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
