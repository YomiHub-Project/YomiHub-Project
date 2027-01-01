import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/start_timeline.dart';

void main() {
  late DateTime now;
  late List<String> lines;
  setUp(() {
    now = DateTime(2027);
    lines = [];
    YhStartTimeline.clock = () => now;
    YhStartTimeline.sink = lines.add;
  });
  tearDown(() {
    YhStartTimeline.clock = DateTime.now;
  });

  void at(int s) => now = DateTime(2027).add(Duration(seconds: s));

  test('slow start: one line with the seconds of every step', () {
    YhStartTimeline.begin('1');
    at(3);
    YhStartTimeline.mark('1', YhStartStep.list);
    at(4);
    YhStartTimeline.mark('1', YhStartStep.pick);
    at(5);
    YhStartTimeline.mark('1', YhStartStep.open);
    at(40);
    YhStartTimeline.finish('1', server: 'Anime47 - 1080p');
    expect(lines, hasLength(1));
    expect(
      lines.single,
      '[Trình phát] Mở tập chậm 40 giây – lấy danh sách máy chủ 3 s, '
      'chọn máy chủ 1 s, mở luồng 1 s, khung hình đầu 35 s'
      ' – máy chủ "Anime47 - 1080p"',
    );
    expect(YhStartTimeline.active('1'), isFalse);
  });

  test('fast start writes nothing', () {
    YhStartTimeline.begin('2');
    at(10);
    YhStartTimeline.finish('2');
    expect(lines, isEmpty);
  });

  test('a step counts once; without begin nothing happens', () {
    YhStartTimeline.begin('3');
    at(2);
    YhStartTimeline.mark('3', YhStartStep.list);
    at(20);
    YhStartTimeline.mark('3', YhStartStep.list);
    YhStartTimeline.finish('3');
    expect(lines.single, contains('danh sách máy chủ 2 s'));
    YhStartTimeline.mark('9', YhStartStep.pick);
    YhStartTimeline.finish('9');
    expect(lines, hasLength(1));
  });

  test('no address in the line', () {
    final s = YhStartTimeline.format(
      {},
      const Duration(seconds: 11),
      'Srv https://cdn.example.com/a/b.m3u8?t=1 HD',
    );
    expect(s, isNot(contains('http')));
    expect(s, contains('máy chủ "Srv HD"'));
  });
}