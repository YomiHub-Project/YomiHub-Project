import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/shader_keep_dialog.dart';

void main() {
  Future<List<bool>> open(WidgetTester tester, ValueNotifier<String> selected) async {
    final answers = <bool>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => answers.add(
              await askKeepShader(context, shader: 'AMD FSR', selected: selected),
            ),
            child: const Text('mở'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle(const Duration(milliseconds: 50));
    expect(find.text('AMD FSR'), findsOneWidget);
    return answers;
  }

  testWidgets('không trả lời trong 10 giây thì không giữ', (tester) async {
    final answers = await open(tester, ValueNotifier('AMD FSR'));
    await tester.pump(const Duration(seconds: 8));
    expect(answers, isEmpty);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(answers, [false]);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('bấm Giữ nguyên thì giữ, bộ đếm dừng', (tester) async {
    final answers = await open(tester, ValueNotifier('AMD FSR'));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(answers, [true]);
    await tester.pump(const Duration(seconds: 15));
    expect(answers, [true]);
  });

  testWidgets('shader bị xoá ở nơi khác thì tự đóng, trang bên dưới còn nguyên', (tester) async {
    final selected = ValueNotifier('AMD FSR');
    final answers = await open(tester, selected);
    selected.value = '';
    await tester.pumpAndSettle();
    expect(answers, [false]);
    expect(find.text('mở'), findsOneWidget);
  });
}
