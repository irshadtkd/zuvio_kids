import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/core/router/app_router.dart';
import 'package:zuvio_kids/core/utils/kid_sound_service.dart';
import 'package:zuvio_kids/features/numbers/presentation/providers/numbers_provider.dart';
import 'package:zuvio_kids/features/numbers/presentation/providers/numbers_state.dart';
import 'package:zuvio_kids/features/numbers/presentation/screens/numbers_congratulations_screen.dart';
import 'package:zuvio_kids/features/numbers/presentation/screens/numbers_revision_screen.dart';
import 'package:zuvio_kids/features/numbers/presentation/widgets/number_revision_tile.dart';
import 'package:zuvio_kids/features/onboarding/presentation/providers/onboarding_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;

  NumbersState readState() =>
      container.read(numbersNotifierProvider).requireValue;

  Future<void> loadNumbers() async {
    await container.read(onboardingNotifierProvider.future);
    await container.read(numbersNotifierProvider.future);
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    KidSoundService.instance.setMuted(true);
    container = ProviderContainer();
  });

  tearDown(() => container.dispose());

  group('Numbers revision state', () {
    test('counts numbers only in order', () async {
      await loadNumbers();
      final notifier = container.read(numbersNotifierProvider.notifier);
      notifier.startRevision('session_1');

      notifier.onRevisionNumberTapped(3);
      expect(readState().revisedCount, 0);

      for (var i = 0; i < 10; i++) {
        notifier.onRevisionNumberTapped(i);
        expect(readState().revisedCount, i + 1);
      }
      expect(readState().isRevisionComplete, isTrue);

      notifier.resetRevision();
      expect(readState().revisedCount, 0);
      expect(readState().isRevisionComplete, isFalse);
    });

    test('completing a session starts revision from zero', () async {
      await loadNumbers();
      final notifier = container.read(numbersNotifierProvider.notifier);
      notifier.startRevision('session_1');
      notifier.onRevisionNumberTapped(0);

      await notifier.completeCurrentSession();

      expect(readState().isSessionCompleted, isTrue);
      expect(readState().revisedCount, 0);
    });
  });

  group('NumbersRevisionScreen', () {
    Future<void> pumpRevision(WidgetTester tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            onGenerateRoute: AppRouter.onGenerateRoute,
            home: NumbersRevisionScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows all numbers of the session and counts them',
        (tester) async {
      await tester.runAsync(loadNumbers);
      container
          .read(numbersNotifierProvider.notifier)
          .startRevision('session_2');
      await pumpRevision(tester);

      expect(find.byType(NumberRevisionTile), findsNWidgets(10));
      expect(find.text('Tap the numbers in order!'), findsOneWidget);

      for (var value = 11; value <= 20; value++) {
        await tester.ensureVisible(find.text('$value'));
        await tester.tap(find.text('$value'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Great counting!'), findsOneWidget);
    });

    testWidgets('leads to congratulations after a completed session',
        (tester) async {
      await tester.runAsync(() async {
        await loadNumbers();
        final notifier = container.read(numbersNotifierProvider.notifier);
        notifier.selectSession('session_1');
        await notifier.completeCurrentSession();
      });
      await pumpRevision(tester);

      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.byType(NumbersCongratulationsScreen), findsOneWidget);
    });
  });
}
