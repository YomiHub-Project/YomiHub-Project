// YomiHub 0.7.2 – log Windows 14/12/2026: AppLogger.classifyMessage làm tràn
// ngăn xếp RegExp ("FormatException: Stack overflow") với một lỗi rất dài
// (trang HTML trả về qua Tor) → logger ném lỗi trong trình bắt lỗi toàn cục.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/utils/log/logger.dart';

String _huge() {
  final b = StringBuffer('Exception: ');
  for (var i = 0; i < 20000; i++) {
    b.write('type foo$i <div class="x">bar</div> ');
  }
  return b.toString(); // ~700 000 ký tự, không có "is not a subtype"
}

void main() {
  test('classifyMessage không ném lỗi với thông điệp rất dài', () {
    expect(() => AppLogger.classifyMessage(_huge(), LogLevel.error),
        returnsNormally);
  });

  test('log() cắt về 16 000 ký tự và không ném lỗi', () {
    final got = <String>[];
    AppLogger.testLogSink = (level, msg) => got.add(msg);
    try {
      expect(() => AppLogger.log(_huge(), logLevel: LogLevel.error),
          returnsNormally);
      expect(got, hasLength(1));
      expect(got.single.length, lessThan(16200));
      expect(got.single, contains('[đã cắt'));
    } finally {
      AppLogger.testLogSink = null;
    }
  });

  test('vẫn phân loại đúng lỗi kiểu dữ liệu ngắn', () {
    final m = AppLogger.classifyMessage(
        "type 'Null' is not a subtype of type 'String'", LogLevel.error);
    expect(m, startsWith('[Lỗi Ứng Dụng]'));
  });

  test('vẫn nhận lỗi mạng ở đầu một thông điệp dài', () {
    final m = AppLogger.classifyMessage(
        'SocketException: Connection refused ${'x' * 50000}', LogLevel.error);
    expect(m, startsWith('[Lỗi Mạng]'));
  });
}
