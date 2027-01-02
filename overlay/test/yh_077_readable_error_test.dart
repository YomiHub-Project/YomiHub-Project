import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/ui/readable_error.dart';

void main() {
  test('bỏ phần kỹ thuật quanh thông báo của tiện ích', () {
    expect(
      readableError(
        'Error: chap: AVSub: AnimeVietsub mới có đến tập 7, chưa có tập này.\n'
        '    at run (<eval>:12:13809)\n',
      ),
      'AVSub: AnimeVietsub mới có đến tập 7, chưa có tập này.',
    );
    expect(readableError(Exception('Hết hạn')), 'Hết hạn');
    expect(readableError('a\n    at <anonymous> (<input>:3)\nb'), 'a\nb');
  });

  test('giữ nguyên câu bình thường và lỗi không còn gì khác', () {
    expect(readableError('Error at line 3 of page'), 'Error at line 3 of page');
    expect(readableError('SocketException: failed'), 'SocketException: failed');
    expect(readableError('chap: 5'), 'chap: 5');
    expect(readableError('Error:'), 'Error:');
    expect(readableError('at native'), 'at native');
    expect(readableError(null), '');
  });

  test('async and constructor frames go too', () {
    expect(
      readableError('Error: Hỏng rồi\n    at async run (<eval>:12:1)\n    at new Promise (<anonymous>)'),
      'Hỏng rồi',
    );
  });

  test('a timeout is told in words', () {
    final plain = readableError(
      TimeoutException('Future not completed', const Duration(minutes: 2)),
    );
    expect(plain, contains('120'));
    expect(plain, isNot(contains('Future')));
    expect(
      readableError(TimeoutException('Trang bận', const Duration(seconds: 90))),
      'Trang bận',
    );
  });
}
