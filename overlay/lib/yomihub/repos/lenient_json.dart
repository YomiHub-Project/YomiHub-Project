import 'dart:convert';

/// YomiHub 0.6.8 – lenient JSON for extension repository indexes.
///
/// Some community repos publish hand-edited indexes that are not valid JSON
/// (log 04/12/2026: `Evamirion/vbook-ext/main/plugin.json` →
/// `FormatException: Unexpected character (at line 94, character 9)`), which
/// used to drop the whole repo with an ERROR on every refresh. The common
/// hand-editing mistakes are repaired outside string literals:
///  * trailing commas before `}` / `]`;
///  * a missing comma between two objects/arrays/values on separate lines
///    (`}` newline `{`);
///  * `//` line comments and `/* … */` block comments;
///  * a UTF-8 BOM.
/// Strict [jsonDecode] is always tried first; [repair] only runs on failure.
class YomiLenientJson {
  YomiLenientJson._();

  /// Decodes [text]; on [FormatException] repairs it once and retries.
  /// [onRepaired] is called (once) when the repaired text was used.
  static dynamic decode(String text, {void Function()? onRepaired}) {
    try {
      return jsonDecode(text);
    } on FormatException {
      final fixed = repair(text);
      if (fixed == text) rethrow;
      final out = jsonDecode(fixed); // throws the real error if still broken
      onRepaired?.call();
      return out;
    }
  }

  /// Returns a repaired copy of [src] (see class doc). Pure and fast: one
  /// pass, string literals and escapes are copied verbatim.
  static String repair(String src) {
    var s = src.startsWith('﻿') ? src.substring(1) : src;
    final b = StringBuffer();
    var i = 0;
    final n = s.length;
    // Last significant (non-space, non-comment) char written, to decide
    // whether a comma is missing before a new value.
    var last = '';
    while (i < n) {
      final c = s[i];
      if (c == '"') {
        final start = i;
        i++;
        while (i < n) {
          final d = s[i];
          if (d == '\\') {
            i += 2;
            continue;
          }
          i++;
          if (d == '"') break;
        }
        if (_needsComma(last)) b.write(',');
        b.write(s.substring(start, i > n ? n : i));
        last = '"';
        continue;
      }
      if (c == '/' && i + 1 < n && s[i + 1] == '/') {
        while (i < n && s[i] != '\n') {
          i++;
        }
        continue;
      }
      if (c == '/' && i + 1 < n && s[i + 1] == '*') {
        final end = s.indexOf('*/', i + 2);
        i = end < 0 ? n : end + 2;
        continue;
      }
      if (c == ' ' || c == '\t' || c == '\n' || c == '\r') {
        b.write(c);
        i++;
        continue;
      }
      if (c == '}' || c == ']') {
        // drop a trailing comma written just before (ignoring whitespace)
        if (last == ',') {
          final str = b.toString();
          final k = str.lastIndexOf(',');
          b
            ..clear()
            ..write(str.substring(0, k))
            ..write(str.substring(k + 1));
        }
        b.write(c);
        last = c;
        i++;
        continue;
      }
      if (c == '{' || c == '[') {
        if (_needsComma(last)) b.write(',');
        b.write(c);
        last = c;
        i++;
        continue;
      }
      if (c == ',' || c == ':') {
        b.write(c);
        last = c;
        i++;
        continue;
      }
      // number / true / false / null token
      final start = i;
      while (i < n && !' \t\r\n,:{}[]"/'.contains(s[i])) {
        i++;
      }
      if (i == start) {
        // unknown single char – copy so jsonDecode reports it
        b.write(c);
        i++;
        last = c;
        continue;
      }
      if (_needsComma(last)) b.write(',');
      b.write(s.substring(start, i));
      last = 'v';
    }
    return b.toString();
  }

  /// A new value directly after a finished value (`}` `]` `"` literal) –
  /// only valid with a comma in between. Keys are strings too, so `"a" "b"`
  /// inside an object also gets a comma; that is still invalid JSON and
  /// jsonDecode will report it.
  static bool _needsComma(String last) => last == '}' || last == ']' || last == '"' || last == 'v';
}
