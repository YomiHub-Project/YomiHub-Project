import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/chapter.dart';
import 'package:mangayomi/modules/manga/detail/providers/state_providers.dart';
import 'package:mangayomi/modules/manga/detail/widgets/chapter_selection_reset_scope.dart';

void main() {
  testWidgets('popping ChapterSelectionResetScope clears selection state', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    // Keep auto-dispose providers alive like LibraryScreen does.
    final longSub = container.listen(isLongPressedStateProvider, (_, _) {});
    final listSub = container.listen(chaptersListStateProvider, (_, _) {});
    addTearDown(longSub.close);
    addTearDown(listSub.close);

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navKey,
          home: const Scaffold(body: Text('home')),
        ),
      ),
    );

    navKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const ChapterSelectionResetScope(
          child: Scaffold(body: Text('detail')),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final sample = Chapter(id: 42, mangaId: 1, name: 'Ch. 1');
    container.read(isLongPressedStateProvider.notifier).update(true);
    container.read(chaptersListStateProvider.notifier).update(sample);
    expect(container.read(isLongPressedStateProvider), isTrue);
    expect(container.read(chaptersListStateProvider), hasLength(1));

    navKey.currentState!.pop();
    await tester.pumpAndSettle();

    expect(container.read(isLongPressedStateProvider), isFalse);
    expect(container.read(chaptersListStateProvider), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a second detail page ends the selection of the one below', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    addTearDown(container.listen(isLongPressedStateProvider, (_, _) {}).close);
    addTearDown(container.listen(chaptersListStateProvider, (_, _) {}).close);
    final navKey = GlobalKey<NavigatorState>();
    MaterialPageRoute<void> page(String name) => MaterialPageRoute<void>(
      builder: (_) =>
          ChapterSelectionResetScope(child: Scaffold(body: Text(name))),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navKey,
          home: const Scaffold(body: Text('home')),
        ),
      ),
    );
    navKey.currentState!.push(page('A'));
    await tester.pumpAndSettle();
    container.read(isLongPressedStateProvider.notifier).update(true);
    container
        .read(chaptersListStateProvider.notifier)
        .update(Chapter(id: 42, mangaId: 1, name: 'Ch. 1'));
    navKey.currentState!.push(page('B'));
    await tester.pumpAndSettle();
    expect(container.read(isLongPressedStateProvider), isFalse);
    expect(container.read(chaptersListStateProvider), isEmpty);
  });

  testWidgets('blocked pop (didPop == false) keeps selection intact', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    final longSub = container.listen(isLongPressedStateProvider, (_, _) {});
    final listSub = container.listen(chaptersListStateProvider, (_, _) {});
    addTearDown(longSub.close);
    addTearDown(listSub.close);

    final navKey = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          navigatorKey: navKey,
          home: const Scaffold(body: Text('home')),
        ),
      ),
    );

    navKey.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => const ChapterSelectionResetScope(
          child: PopScope(
            canPop: false,
            child: Scaffold(body: Text('blocked')),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final sample = Chapter(id: 7, mangaId: 1, name: 'Ch. 7');
    container.read(isLongPressedStateProvider.notifier).update(true);
    container.read(chaptersListStateProvider.notifier).update(sample);

    await navKey.currentState!.maybePop();
    await tester.pumpAndSettle();

    // maybePop answers true for a page that blocks it: look at the page.
    expect(find.text('blocked'), findsOneWidget);
    expect(container.read(isLongPressedStateProvider), isTrue);
    expect(container.read(chaptersListStateProvider), hasLength(1));
  });
}
