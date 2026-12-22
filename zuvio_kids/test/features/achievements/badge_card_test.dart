import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuvio_kids/core/l10n/app_localizations.dart';
import 'package:zuvio_kids/features/achievements/data/datasources/badge_datasource.dart';
import 'package:zuvio_kids/features/achievements/presentation/widgets/badge_card.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('BadgeCard fits a small phone tile in $locale',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  for (final badge in BadgeDatasource.allBadges)
                    SizedBox(
                      width: 83,
                      height: 92,
                      child: BadgeCard(badge: badge),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  }
}
