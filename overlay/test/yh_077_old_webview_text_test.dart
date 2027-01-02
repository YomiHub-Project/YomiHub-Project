import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/modules/manga/download/providers/download_gate.dart';
import 'package:mangayomi/yomihub/player/web_capture.dart';

void main() {
  test('WebView cũ: câu báo lỗi nhắc cập nhật, không bị cắt', () {
    final old = YomiWebCapture.notFoundText('74.0.3729.185');
    expect(old, contains('Android System WebView'));
    expect(shortDownloadError(CaptureException(old)), isNot(endsWith('…')));
  });

  test('WebView mới hoặc không rõ bản: giữ câu ngắn', () {
    for (final v in ['159.0.8154.107', '110.0', '', 'x']) {
      expect(YomiWebCapture.notFoundText(v), isNot(contains('WebView')));
    }
  });
}
