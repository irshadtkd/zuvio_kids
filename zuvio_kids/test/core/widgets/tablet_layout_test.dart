import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/core/widgets/kid_screen_scaler.dart';
import 'package:zuvio_kids/features/achievements/presentation/screens/trophy_room_screen.dart';
import 'package:zuvio_kids/features/alphabet/presentation/screens/alphabet_hub_screen.dart';
import 'package:zuvio_kids/features/animals/presentation/screens/animals_hub_screen.dart';
import 'package:zuvio_kids/features/numbers/presentation/screens/numbers_congratulations_screen.dart';
import 'package:zuvio_kids/features/numbers/presentation/screens/numbers_hub_screen.dart';
import 'package:zuvio_kids/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:zuvio_kids/features/puzzle/presentation/screens/puzzle_sessions_screen.dart';
import 'package:zuvio_kids/features/shapes/presentation/screens/shapes_hub_screen.dart';

const _tabletSizes = {
  'iPad upright': Size(768, 1024),
  'iPad sideways': Size(1024, 768),
  'iPad Pro upright': Size(1024, 1366),
  'iPad Pro sideways': Size(1366, 1024),
  'Android tablet upright': Size(800, 1280),
  'Android tablet sideways': Size(1280, 800),
};

const _screens = <Widget>[
  AlphabetHubScreen(),
  NumbersHubScreen(),
  NumbersCongratulationsScreen(),
  ShapesHubScreen(),
  AnimalsHubScreen(),
  PuzzleSessionsScreen(),
  TrophyRoomScreen(),
  OnboardingScreen(),
];

void _useScreen(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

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

  test('only tablets are scaled', () {
    expect(KidScreenScaler.scaleFor(const Size(390, 844)), 1);
    expect(KidScreenScaler.scaleFor(const Size(844, 390)), 1);
    for (final size in _tabletSizes.values) {
      expect(KidScreenScaler.scaleFor(size), greaterThan(1));
    }
  });

  testWidgets('rotating a tablet keeps state and taps working',
      (tester) async {
    var taps = 0;
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final home = Scaffold(
      body: Column(
        children: [
          TextField(controller: controller),
          ElevatedButton(onPressed: () => taps++, child: const Text('tap')),
        ],
      ),
    );

    _useScreen(tester, const Size(768, 1024));
    await tester.pumpWidget(_app(home));
    final before = tester.state(find.byType(EditableText));
    await tester.tap(find.text('tap'));

    tester.view.physicalSize = const Size(1024, 768);
    await tester.pumpAndSettle();
    await tester.tap(find.text('tap'));

    expect(tester.state(find.byType(EditableText)), same(before));
    expect(taps, 2);
  });

  for (final MapEntry(key: name, value: size) in _tabletSizes.entries) {
    for (final screen in _screens) {
      testWidgets('${screen.runtimeType} fits $name', (tester) async {
        _useScreen(tester, size);
        await tester.pumpWidget(_app(screen));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
      });
    }
  }
}
