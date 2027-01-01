import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/models/manga.dart';
import 'package:mangayomi/modules/more/settings/reader/providers/reader_state_provider.dart';
import 'package:mangayomi/modules/main_view/providers/tv_mode_provider.dart';
import 'package:mangayomi/modules/widgets/base_library_tab_screen.dart';
import 'package:mangayomi/yomihub/ui/readable_error.dart';

class _Host extends ConsumerStatefulWidget {
  const _Host(this.wanted);
  final ItemType? wanted;
  @override
  ConsumerState<_Host> createState() => _HostState();
}

class _HostState extends BaseLibraryTabScreenState<_Host> {
  @override
  String get title => '';
  @override
  ItemType? get initialItemType => widget.wanted;
  @override
  Widget buildTab(ItemType type) => const SizedBox();
  @override
  Widget build(BuildContext context) => Text(
    getCurrentItemType().name,
    textDirection: TextDirection.ltr,
  );
}

class _Hide extends HideItemsState {
  _Hide(this.items);
  final List<String> items;
  @override
  List<String> build() => items;
}

class _NotTv extends AnimeOnlyTvMode {
  @override
  bool build() => false;
}

Future<void> _open(
  WidgetTester t,
  ItemType? wanted, [
  List<String> hidden = const [],
]) => t.pumpWidget(
  ProviderScope(
    overrides: [
      hideItemsStateProvider.overrideWith(() => _Hide(hidden)),
      animeOnlyTvModeProvider.overrideWith(_NotTv.new),
    ],
    child: _Host(wanted),
  ),
);

void main() {
  testWidgets('the screen opens on the tab asked for', (t) async {
    await _open(t, ItemType.anime);
    expect(find.text('anime'), findsOneWidget);
  });

  testWidgets('no wish opens the first tab', (t) async {
    await _open(t, null);
    expect(find.text('manga'), findsOneWidget);
  });

  testWidgets('a hidden tab falls back to the first one', (t) async {
    await _open(t, ItemType.anime, const ['/AnimeLibrary']);
    expect(find.text('anime'), findsNothing);
    expect(find.text('manga'), findsOneWidget);
  });

  test('a source error is shown without the script prefix', () {
    expect(
      readableError('Error: search: CLOUDFLARE: mở nguồn bằng trình duyệt'),
      'CLOUDFLARE: mở nguồn bằng trình duyệt',
    );
  });
}
