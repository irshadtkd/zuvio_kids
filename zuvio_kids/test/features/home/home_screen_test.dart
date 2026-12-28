import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_fit_grid.dart';
import 'package:zuvio_kids/core/widgets/kid_screen_scaler.dart';
import 'package:zuvio_kids/features/adventure/presentation/widgets/adventure_banner.dart';
import 'package:zuvio_kids/features/home/presentation/screens/home_screen.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/category_card.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/silly_button.dart';
import 'package:zuvio_kids/features/home/presentation/widgets/silly_picture.dart';
import 'package:zuvio_kids/features/listening/presentation/widgets/listen_play_banner.dart';

const _sizes = {
  'small phone': Size(360, 640),
  'phone': Size(390, 844),
  'iPad upright': Size(768, 1024),
  'iPad sideways': Size(1024, 768),
};

void main() {
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('Home shows games and lessons on a $name',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      KidSoundService.instance.setMuted(true);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => KidScreenScaler(child: child!),
            home: const HomeScreen(),
          ),
        ),
      );
      // Home never stops moving, so it can't settle
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byType(AdventureBanner), findsOneWidget);
      expect(find.byType(ListenPlayBanner), findsOneWidget);
      expect(find.byType(CategoryCard), findsWidgets);

      // The giggling face plays a surprise without leaving Home
      final face = find.byType(SillyButton).first;
      final faceWidth = tester.getRect(face).width;
      // Held for a moment, like a child does, so the card reacts as well
      final finger = await tester.startGesture(tester.getCenter(face));
      await tester.pump(const Duration(milliseconds: 200));
      await finger.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(SillyPicture), findsOneWidget);
      expect(find.byType(HomeScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.byType(SillyPicture), findsNothing);
      // The card springs back to its own size
      expect(tester.getRect(face).width, moreOrLessEquals(faceWidth));

      // Every card can be reached, down to the last one
      await tester.scrollUntilVisible(
        find.text('My World'),
        80,
        scrollable: find.descendant(
          of: find.byType(KidFitGrid),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });
  }
}
