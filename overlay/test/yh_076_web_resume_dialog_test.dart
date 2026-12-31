// YomiHub 0.7.6 – Nhóm V: kiểm tra tĩnh & an toàn ES5 cho watchResumeDialog trong _frameScript.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _extractFrameScript(String source) {
  final start = source.indexOf('static const _frameScript = r"""');
  if (start == -1) {
    throw StateError('Không tìm thấy _frameScript trong web_player.dart');
  }
  final bodyStart = source.indexOf('\n', start) + 1;
  final bodyEnd = source.indexOf('""";', bodyStart);
  if (bodyEnd == -1) {
    throw StateError('Không tìm thấy kết thúc _frameScript trong web_player.dart');
  }
  return source.substring(bodyStart, bodyEnd);
}

String _extractFunction(String script, String name) {
  final marker = 'function $name(';
  final start = script.indexOf(marker);
  if (start == -1) {
    throw StateError('Không tìm thấy hàm $name trong _frameScript');
  }
  final openBrace = script.indexOf('{', start);
  if (openBrace == -1) {
    throw StateError('Không tìm thấy dấu { mở hàm $name');
  }
  var depth = 0;
  var inSingle = false;
  var inDouble = false;
  var inLineComment = false;
  var escaped = false;
  for (var i = openBrace; i < script.length; i++) {
    final ch = script[i];
    if (inLineComment) {
      if (ch == '\n') inLineComment = false;
      continue;
    }
    if (escaped) {
      escaped = false;
      continue;
    }
    if (inSingle) {
      if (ch == r'\') {
        escaped = true;
      } else if (ch == "'") {
        inSingle = false;
      }
      continue;
    }
    if (inDouble) {
      if (ch == r'\') {
        escaped = true;
      } else if (ch == '"') {
        inDouble = false;
      }
      continue;
    }
    if (ch == '/' && i + 1 < script.length && script[i + 1] == '/') {
      inLineComment = true;
      i++;
      continue;
    }
    if (ch == "'") {
      inSingle = true;
    } else if (ch == '"') {
      inDouble = true;
    } else if (ch == '{') {
      depth++;
    } else if (ch == '}') {
      depth--;
      if (depth == 0) {
        return script.substring(start, i + 1);
      }
    }
  }
  throw StateError('Không đóng được ngoặc hàm $name');
}

void main() {
  late String frameScript;
  late String fnSource;

  setUpAll(() {
    final src = File('lib/yomihub/player/web_player.dart').readAsStringSync();
    frameScript = _extractFrameScript(src);
    fnSource = _extractFunction(frameScript, 'watchResumeDialog');
  });

  test('watchResumeDialog được gọi trong _frameScript', () {
    expect(RegExp(r'\bwatchResumeDialog\s*\(\s*\)\s*;').hasMatch(frameScript), isTrue);
  });

  test('tuân thủ ES5 tuyệt đối (tương thích Chromium 44)', () {
    expect(fnSource.contains('=>'), isFalse, reason: 'Không dùng arrow function');
    expect(RegExp(r'\blet\b').hasMatch(fnSource), isFalse, reason: 'Không dùng let');
    expect(RegExp(r'\bconst\b').hasMatch(fnSource), isFalse, reason: 'Không dùng const');
    expect(
      RegExp(r'for\s*\([^)]*\bof\b').hasMatch(fnSource),
      isFalse,
      reason: 'Không dùng for..of',
    );
    expect(fnSource.contains('.find('), isFalse, reason: 'Không dùng Array.find');
    expect(fnSource.contains('.includes('), isFalse, reason: 'Không dùng .includes');
    expect(fnSource.contains('`'), isFalse, reason: 'Không dùng template literal');
    expect(fnSource.contains('...'), isFalse, reason: 'Không dùng spread/rest');
    expect(
      RegExp(r'\bclass\s+[A-Za-z_$]').hasMatch(fnSource),
      isFalse,
      reason: 'Không dùng ES6 class',
    );
  });

  test('có đủ cụm từ tiếng Việt và tiếng Anh cho hai nút bắt buộc', () {
    for (final phrase in [
      'xem tiếp',
      'continue',
      'resume',
      'từ đầu',
      'xem từ đầu',
      'start over',
      'from the beginning',
    ]) {
      expect(fnSource, contains("'$phrase'"));
    }
  });

  test('có giới hạn thời gian 60000 ms, hủy interval và chỉ bấm mỗi hộp một lần', () {
    expect(fnSource, contains('60000'));
    expect(fnSource, contains('clearInterval'));
    expect(fnSource, contains('data-yh-resume-clicked'));
    expect(fnSource, contains('seen.indexOf(box)'));
    expect(fnSource, contains('seen.push(box)'));
  });

  test('có kiểm tra hiển thị và chặn body/documentElement làm hộp chung', () {
    expect(fnSource, contains('getBoundingClientRect'));
    expect(fnSource, contains('getComputedStyle'));
    expect(fnSource, contains("'none'"));
    expect(fnSource, contains("'hidden'"));
    expect(fnSource, contains('document.body'));
    expect(fnSource, contains('document.documentElement'));
  });

  test('có danh sách chặn liên kết ngoài, đăng nhập, xác minh/CAPTCHA, quảng cáo/tải xuống', () {
    for (final token in [
      '_blank',
      'javascript:',
      'href',
      'đăng nhập',
      'đăng ký',
      'xác minh',
      'quảng cáo',
      'tải ngay',
      'tải xuống',
      'cài đặt',
      'login',
      'register',
      'verify',
      'verification',
      'captcha',
      'cloudflare',
      'human',
      'robot',
      'turnstile',
      'recaptcha',
      'hcaptcha',
      'sponsor',
      'sponsored',
      'download',
      'install',
      r'input[type="password"]',
      '.cf-turnstile',
      '.g-recaptcha',
      '.h-captcha',
    ]) {
      expect(fnSource, contains(token), reason: 'Thiếu chặn: $token');
    }
  });
}
