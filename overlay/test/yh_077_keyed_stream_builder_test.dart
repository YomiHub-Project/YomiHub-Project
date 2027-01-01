import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/ui/keyed_stream_builder.dart';

void main() {
  testWidgets('opens once per key and can be removed and shown again', (
    tester,
  ) async {
    final opened = <Object?>[];
    Widget page(Object? key, {bool shown = true}) => Directionality(
      textDirection: TextDirection.ltr,
      child: shown
          ? KeyedStreamBuilder<String>(
              streamKey: key,
              create: () {
                opened.add(key);
                final c = StreamController<String>(); // one listener only
                c.add('data $key');
                return c.stream;
              },
              builder: (_, s) => Text(s.data ?? 'none'),
            )
          : const SizedBox(),
    );

    await tester.pumpWidget(page(1));
    await tester.pump();
    expect(find.text('data 1'), findsOneWidget);
    await tester.pumpWidget(page(1));
    await tester.pumpWidget(page(1));
    expect(opened, [1]);

    await tester.pumpWidget(page(1, shown: false));
    await tester.pumpWidget(page(1));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('data 1'), findsOneWidget);

    await tester.pumpWidget(page(2));
    expect(find.text('data 1'), findsNothing);
    await tester.pump();
    expect(find.text('data 2'), findsOneWidget);
    expect(opened, [1, 1, 2]);
  });
}
