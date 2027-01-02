import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/l10n/generated/app_localizations.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/models/settings.dart';
import 'package:mangayomi/modules/library/widgets/active_filter_chips.dart';

Widget _wrap(ProviderContainer container, Widget child) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  test('activeFilterChipsProvider defaults to true and toggles cleanly', () {
    expect(kShowActiveFilterChipsPrefKey, 'showActiveFilterChips');
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(activeFilterChipsProvider), isTrue);
    container.read(activeFilterChipsProvider.notifier).set(false);
    expect(container.read(activeFilterChipsProvider), isFalse);
    container.read(activeFilterChipsProvider.notifier).set(true);
    expect(container.read(activeFilterChipsProvider), isTrue);
  });

  testWidgets('ActiveFilterChips hides when toggle is off and shows when on', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = Settings()..libraryFilterMangasDownloadType = 1;
    await tester.pumpWidget(
      _wrap(
        container,
        ActiveFilterChips(itemType: ItemType.manga, settings: settings),
      ),
    );
    await tester.pump();
    expect(find.byType(InputChip), findsOneWidget);

    container.read(activeFilterChipsProvider.notifier).set(false);
    await tester.pump();
    expect(find.byType(InputChip), findsNothing);

    container.read(activeFilterChipsProvider.notifier).set(true);
    await tester.pump();
    expect(find.byType(InputChip), findsOneWidget);
  });

  testWidgets('ActiveFilterChips stays empty when no filter is active', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final settings = Settings();
    await tester.pumpWidget(
      _wrap(
        container,
        ActiveFilterChips(itemType: ItemType.manga, settings: settings),
      ),
    );
    await tester.pump();
    expect(find.byType(InputChip), findsNothing);
  });
}
