import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

/// Text of an error as shown to the person. An extension's own message reaches
/// the app wrapped by the script engine: a leading "Error: chap: " and trailing
/// "at run (<eval>:12:13809)" lines. The log keeps the full text; on screen
/// only the sentence written for the reader is useful.
String readableError(Object? error) {
  final full = _timedOut((error ?? '').toString().trim());
  final lines = full
      .split('\n')
      .where((l) => !_frame.hasMatch(l))
      .join('\n')
      .trim();
  final text = lines.replaceFirst(_prefix, '').trim();
  return text.isEmpty ? full : text;
}

// "at run (<eval>:12:13809)", "at <anonymous> (<input>:3)", "at native"
final _frame = RegExp(r'^\s*at\s+(?:(?:async|new)\s+)?(?:\S+\s+)?\(?(?:<[^>]+>|native)[^)]*\)?\s*$');

// "Exception: ", "Error: ", then the script's entry point: "chap: ", "toc: "…
final _prefix = RegExp(
  r'^(?:(?:Exception|Error|JSError|JsError)\s*:\s*)+'
  r'(?:(?:chap|toc|detail|search|home|page|gen|genre|track)\s*:\s*)?',
);

// "TimeoutException after 0:02:00.000000: Future not completed"
final _timeout = RegExp(
  r'^(?:Exception:\s*)?TimeoutException after (\d+):(\d+):(\d+)[.\d]*: (.+)$',
  dotAll: true,
);

/// The sentence inside a timeout, or one in its place when there is only the
/// system's own "Future not completed".
String _timedOut(String text) {
  final m = _timeout.firstMatch(text);
  if (m == null) return text;
  if (m[4]!.trim() != 'Future not completed') return m[4]!.trim();
  final seconds =
      int.parse(m[1]!) * 3600 + int.parse(m[2]!) * 60 + int.parse(m[3]!);
  return tr(
    'Trang của tiện ích không phản hồi sau {p0} giây (có thể trang đang lỗi hoặc bị nhà mạng chặn) – thử bật VPN/Tor cho tiện ích hoặc đổi tên miền.',
    {'p0': '$seconds'},
  );
}
