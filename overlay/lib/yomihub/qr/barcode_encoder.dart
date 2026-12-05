import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

/// Supported 1D linear barcode symbologies for YomiHub 0.6.8.
enum YomiBarcodeFormat {
  code128('code128', 'Code 128'),
  ean13('ean13', 'EAN-13'),
  upca('upca', 'UPC-A'),
  code39('code39', 'Code 39'),
  itf('itf', 'ITF');

  final String id;
  final String label;

  const YomiBarcodeFormat(this.id, this.label);
}

/// Validation or encoding failure with a user-facing localized message.
class BarcodeValidationException implements Exception {
  final String message;

  const BarcodeValidationException(this.message);

  @override
  String toString() => message;
}

/// Result of encoding a 1D barcode into a binary module sequence (`'1'` = bar,
/// `'0'` = space).
class EncodedBarcode {
  final YomiBarcodeFormat format;
  final String input;
  final String normalizedData;
  final String modules;
  final int quietZoneLeft;
  final int quietZoneRight;
  final Set<int> guardIndices;

  const EncodedBarcode({
    required this.format,
    required this.input,
    required this.normalizedData,
    required this.modules,
    this.quietZoneLeft = 10,
    this.quietZoneRight = 10,
    this.guardIndices = const <int>{},
  });

  int get moduleCount => modules.length;
}

/// Pure-Dart encoder for Code 128, EAN-13, UPC-A, Code 39, and ITF (Interleaved
/// 2 of 5).
class YomiBarcodeEncoder {
  YomiBarcodeEncoder._();

  // L-codes for EAN-13 / UPC-A (7 modules each, odd parity).
  static const List<String> _eanL = [
    '0001101', // 0
    '0011001', // 1
    '0010011', // 2
    '0111101', // 3
    '0100011', // 4
    '0110001', // 5
    '0101111', // 6
    '0111011', // 7
    '0110111', // 8
    '0001011', // 9
  ];

  // Parity pattern for the 6 left digits of EAN-13 keyed by the leading digit.
  static const List<String> _ean13Parity = [
    'LLLLLL', // 0
    'LLGLGG', // 1
    'LLGGLG', // 2
    'LLGGGL', // 3
    'LGLLGG', // 4
    'LGGLLG', // 5
    'LGGGLL', // 6
    'LGLGLG', // 7
    'LGLGGL', // 8
    'LGGLGL', // 9
  ];

  // ISO/IEC 15417 Code 128 symbol patterns 0..106 (bar/space element widths).
  static const List<String> _code128Patterns = [
    '212222', '222122', '222221', '121223', '121322', // 0..4
    '131222', '122213', '122312', '132212', '221213', // 5..9
    '221312', '231212', '112232', '122132', '122231', // 10..14
    '113222', '123122', '123221', '223211', '221132', // 15..19
    '221231', '213212', '223112', '312131', '311222', // 20..24
    '321122', '321221', '312212', '322112', '322211', // 25..29
    '212123', '212321', '232121', '111323', '131123', // 30..34
    '131321', '112313', '132113', '132311', '211313', // 35..39
    '231113', '231311', '112133', '112331', '132131', // 40..44
    '113123', '113321', '133121', '313121', '211331', // 45..49
    '231131', '213113', '213311', '213131', '311123', // 50..54
    '311321', '331121', '312113', '312311', '332111', // 55..59
    '314111', '221411', '431111', '111224', '111422', // 60..64
    '121124', '121421', '141122', '141221', '112214', // 65..69
    '112412', '122114', '122411', '142112', '142211', // 70..74
    '241211', '221114', '413111', '241112', '134111', // 75..79
    '111242', '121142', '121241', '114212', '124112', // 80..84
    '124211', '411212', '421112', '421211', '212141', // 85..89
    '214121', '412121', '111143', '111341', '131141', // 90..94
    '114113', '114311', '411113', '411311', '113141', // 95..99
    '114131', '311141', '411131', '211412', '211214', // 100..104
    '211232', '2331112', // 105 (Start C), 106 (Stop)
  ];

  // ISO/IEC 16388 Code 39 patterns (B S B S B S B S B, n=narrow, w=wide).
  static const Map<String, String> _code39Patterns = {
    '0': 'nnnwwnwnn',
    '1': 'wnnwnnnnw',
    '2': 'nnwwnnnnw',
    '3': 'wnwwnnnnn',
    '4': 'nnnwwnnnw',
    '5': 'wnnwwnnnn',
    '6': 'nnwwwnnnn',
    '7': 'nnnwnnwnw',
    '8': 'wnnwnnwnn',
    '9': 'nnwwnnwnn',
    'A': 'wnnnnwnnw',
    'B': 'nnwnnwnnw',
    'C': 'wnwnnwnnn',
    'D': 'nnnnwwnnw',
    'E': 'wnnnwwnnn',
    'F': 'nnwnwwnnn',
    'G': 'nnnnnwwnw',
    'H': 'wnnnnwwnn',
    'I': 'nnwnnwwnn',
    'J': 'nnnnwwwnn',
    'K': 'wnnnnnnww',
    'L': 'nnwnnnnww',
    'M': 'wnwnnnnwn',
    'N': 'nnnnwnnww',
    'O': 'wnnnwnnwn',
    'P': 'nnwnwnnwn',
    'Q': 'nnnnnnwww',
    'R': 'wnnnnnwwn',
    'S': 'nnwnnnwwn',
    'T': 'nnnnwnwwn',
    'U': 'wwnnnnnnw',
    'V': 'nwwnnnnnw',
    'W': 'wwwnnnnnn',
    'X': 'nwnnwnnnw',
    'Y': 'wwnnwnnnn',
    'Z': 'nwwnwnnnn',
    '-': 'nwnnnnwnw',
    '.': 'wwnnnnwnn',
    ' ': 'nwwnnnwnn',
    '*': 'nwnnwnwnn',
    '\$': 'nwnwnwnnn',
    '/': 'nwnwnnnwn',
    '+': 'nwnnnwnwn',
    '%': 'nnnwnwnwn',
  };

  // Interleaved 2 of 5 digit element widths (5 elements: 2 wide, 3 narrow).
  static const List<String> _itfPatterns = [
    'nnwwn', // 0
    'wnnnw', // 1
    'nwnnw', // 2
    'wwnnn', // 3
    'nnwnw', // 4
    'wnwnn', // 5
    'nwwnn', // 6
    'nnnww', // 7
    'wnnwn', // 8
    'nwnwn', // 9
  ];

  static final RegExp _digitsOnly = RegExp(r'^[0-9]+$');

  /// Validates [rawInput] for [format], returning `null` if valid or a
  /// localized error message otherwise.
  static String? validate(YomiBarcodeFormat format, String rawInput) {
    try {
      encode(format, rawInput);
      return null;
    } on BarcodeValidationException catch (e) {
      return e.message;
    }
  }

  /// Encodes [rawInput] according to [format], throwing
  /// [BarcodeValidationException] if the input is invalid.
  static EncodedBarcode encode(YomiBarcodeFormat format, String rawInput) {
    final s = rawInput.trim();
    if (s.isEmpty) {
      throw BarcodeValidationException(
        tr('Vui lòng nhập nội dung để tạo mã vạch.'),
      );
    }
    return switch (format) {
      YomiBarcodeFormat.code128 => _encodeCode128(s),
      YomiBarcodeFormat.ean13 => _encodeEan13(s),
      YomiBarcodeFormat.upca => _encodeUpcA(s),
      YomiBarcodeFormat.code39 => _encodeCode39(s),
      YomiBarcodeFormat.itf => _encodeItf(s),
    };
  }

  /// Computes the GS1 Modulo-10 check digit for a 12-digit EAN-13 prefix.
  static int computeEan13CheckDigit(String digits12) {
    if (digits12.length != 12 || !_digitsOnly.hasMatch(digits12)) {
      throw BarcodeValidationException(
        tr('Mã EAN-13 phải gồm 12 chữ số (tự tính số kiểm tra) hoặc 13 chữ số.'),
      );
    }
    var sum = 0;
    for (var i = 0; i < 12; i++) {
      final d = digits12.codeUnitAt(i) - 48;
      sum += i.isEven ? d : d * 3;
    }
    return (10 - (sum % 10)) % 10;
  }

  /// Computes the Modulo-10 check digit for an 11-digit UPC-A prefix.
  static int computeUpcaCheckDigit(String digits11) {
    if (digits11.length != 11 || !_digitsOnly.hasMatch(digits11)) {
      throw BarcodeValidationException(
        tr('Mã UPC-A phải gồm 11 chữ số (tự tính số kiểm tra) hoặc 12 chữ số.'),
      );
    }
    var sum = 0;
    for (var i = 0; i < 11; i++) {
      final d = digits11.codeUnitAt(i) - 48;
      sum += i.isEven ? d * 3 : d;
    }
    return (10 - (sum % 10)) % 10;
  }

  static String _eanR(int digit) {
    final l = _eanL[digit];
    final buf = StringBuffer();
    for (var i = 0; i < l.length; i++) {
      buf.write(l.codeUnitAt(i) == 48 ? '1' : '0');
    }
    return buf.toString();
  }

  static String _eanG(int digit) {
    final r = _eanR(digit);
    final buf = StringBuffer();
    for (var i = r.length - 1; i >= 0; i--) {
      buf.writeCharCode(r.codeUnitAt(i));
    }
    return buf.toString();
  }

  static EncodedBarcode _encodeEan13(String s) {
    if (!_digitsOnly.hasMatch(s)) {
      throw BarcodeValidationException(
        tr('Mã EAN-13 chỉ được chứa chữ số (0–9).'),
      );
    }
    if (s.length != 12 && s.length != 13) {
      throw BarcodeValidationException(
        tr('Mã EAN-13 phải gồm 12 chữ số (tự tính số kiểm tra) hoặc 13 chữ số.'),
      );
    }
    final check = computeEan13CheckDigit(s.substring(0, 12));
    if (s.length == 13 && (s.codeUnitAt(12) - 48) != check) {
      throw BarcodeValidationException(
        tr('Số kiểm tra EAN-13 không hợp lệ (kỳ vọng {p0}).', {
          'p0': check.toString(),
        }),
      );
    }
    final full = s.length == 12 ? '$s$check' : s;
    final firstDigit = full.codeUnitAt(0) - 48;
    final parity = _ean13Parity[firstDigit];
    final buf = StringBuffer()..write('101');
    for (var i = 0; i < 6; i++) {
      final d = full.codeUnitAt(i + 1) - 48;
      buf.write(parity.codeUnitAt(i) == 76 ? _eanL[d] : _eanG(d)); // 'L' = 76
    }
    buf.write('01010');
    for (var i = 7; i < 13; i++) {
      final d = full.codeUnitAt(i) - 48;
      buf.write(_eanR(d));
    }
    buf.write('101');

    return EncodedBarcode(
      format: YomiBarcodeFormat.ean13,
      input: s,
      normalizedData: full,
      modules: buf.toString(),
      quietZoneLeft: 11,
      quietZoneRight: 9,
      guardIndices: const {0, 1, 2, 45, 46, 47, 48, 49, 92, 93, 94},
    );
  }

  static EncodedBarcode _encodeUpcA(String s) {
    if (!_digitsOnly.hasMatch(s)) {
      throw BarcodeValidationException(
        tr('Mã UPC-A chỉ được chứa chữ số (0–9).'),
      );
    }
    if (s.length != 11 && s.length != 12) {
      throw BarcodeValidationException(
        tr('Mã UPC-A phải gồm 11 chữ số (tự tính số kiểm tra) hoặc 12 chữ số.'),
      );
    }
    final check = computeUpcaCheckDigit(s.substring(0, 11));
    if (s.length == 12 && (s.codeUnitAt(11) - 48) != check) {
      throw BarcodeValidationException(
        tr('Số kiểm tra UPC-A không hợp lệ (kỳ vọng {p0}).', {
          'p0': check.toString(),
        }),
      );
    }
    final full = s.length == 11 ? '$s$check' : s;
    final buf = StringBuffer()..write('101');
    for (var i = 0; i < 6; i++) {
      buf.write(_eanL[full.codeUnitAt(i) - 48]);
    }
    buf.write('01010');
    for (var i = 6; i < 12; i++) {
      buf.write(_eanR(full.codeUnitAt(i) - 48));
    }
    buf.write('101');

    return EncodedBarcode(
      format: YomiBarcodeFormat.upca,
      input: s,
      normalizedData: full,
      modules: buf.toString(),
      quietZoneLeft: 10,
      quietZoneRight: 10,
      guardIndices: const {
        0, 1, 2, 3, 4, 5, 6, 7, 8, 9, // start guard + 1st digit
        45, 46, 47, 48, 49, // center guard
        85, 86, 87, 88, 89, 90, 91, 92, 93, 94, // last digit + end guard
      },
    );
  }

  static EncodedBarcode _encodeCode39(String s) {
    for (var i = 0; i < s.length; i++) {
      final ch = s[i];
      if (ch == '*' || !_code39Patterns.containsKey(ch)) {
        throw BarcodeValidationException(
          tr('Mã Code 39 chỉ hỗ trợ chữ hoa A–Z, số 0–9, dấu cách và các ký tự - . / + % hoặc dấu đô-la.'),
        );
      }
    }
    final wrapped = '*$s*';
    final buf = StringBuffer();
    for (var i = 0; i < wrapped.length; i++) {
      if (i > 0) buf.write('0'); // narrow inter-character space
      final pat = _code39Patterns[wrapped[i]]!;
      for (var k = 0; k < pat.length; k++) {
        final isBar = k.isEven;
        final width = pat.codeUnitAt(k) == 119 ? 3 : 1; // 'w' = 119
        buf.write((isBar ? '1' : '0') * width);
      }
    }
    return EncodedBarcode(
      format: YomiBarcodeFormat.code39,
      input: s,
      normalizedData: s,
      modules: buf.toString(),
      quietZoneLeft: 10,
      quietZoneRight: 10,
    );
  }

  static EncodedBarcode _encodeItf(String s) {
    if (!_digitsOnly.hasMatch(s)) {
      throw BarcodeValidationException(
        tr('Mã ITF chỉ được chứa chữ số (0–9).'),
      );
    }
    if (s.length.isOdd) {
      throw BarcodeValidationException(
        tr('Mã ITF yêu cầu số lượng chữ số chẵn (2, 4, 6, 8…).'),
      );
    }
    final buf = StringBuffer()..write('1010');
    for (var i = 0; i < s.length; i += 2) {
      final barPat = _itfPatterns[s.codeUnitAt(i) - 48];
      final spacePat = _itfPatterns[s.codeUnitAt(i + 1) - 48];
      for (var k = 0; k < 5; k++) {
        final barW = barPat.codeUnitAt(k) == 119 ? 3 : 1;
        final spaceW = spacePat.codeUnitAt(k) == 119 ? 3 : 1;
        buf.write('1' * barW);
        buf.write('0' * spaceW);
      }
    }
    buf.write('11101');
    return EncodedBarcode(
      format: YomiBarcodeFormat.itf,
      input: s,
      normalizedData: s,
      modules: buf.toString(),
      quietZoneLeft: 10,
      quietZoneRight: 10,
    );
  }

  static bool _canCodeA(int cu) => cu >= 0 && cu <= 95;
  static bool _canCodeB(int cu) => cu >= 32 && cu <= 127;
  static bool _isDigit(int cu) => cu >= 48 && cu <= 57;

  static int _valueInA(int cu) => cu < 32 ? cu + 64 : cu - 32;
  static int _valueInB(int cu) => cu - 32;

  static EncodedBarcode _encodeCode128(String s) {
    final cu = s.codeUnits;
    for (final c in cu) {
      if (c > 127) {
        throw BarcodeValidationException(
          tr('Mã Code 128 chỉ hỗ trợ ký tự ASCII (mã 0–127).'),
        );
      }
    }
    final n = cu.length;
    const inf = 1 << 29;
    // dp[i][set]: minimum number of symbols to encode cu[i..n-1] starting in
    // code set 0=A, 1=B, 2=C.
    final dp = List.generate(n + 1, (_) => [inf, inf, inf]);
    final choiceCode = List.generate(n + 1, (_) => [0, 0, 0]);
    final choiceStep = List.generate(n + 1, (_) => [0, 0, 0]);
    final choiceNextSet = List.generate(n + 1, (_) => [0, 0, 0]);
    final choiceShift = List.generate(n + 1, (_) => [false, false, false]);
    dp[n][0] = 0;
    dp[n][1] = 0;
    dp[n][2] = 0;

    for (var i = n - 1; i >= 0; i--) {
      final c = cu[i];
      final hasTwoDigits = i + 1 < n && _isDigit(c) && _isDigit(cu[i + 1]);
      for (var set = 0; set < 3; set++) {
        var best = inf;
        // 1) Direct consumption in current set (preferred on ties).
        if (set == 0 && _canCodeA(c)) {
          final cand = 1 + dp[i + 1][0];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = _valueInA(c);
            choiceStep[i][set] = 1;
            choiceNextSet[i][set] = 0;
            choiceShift[i][set] = false;
          }
        } else if (set == 1 && _canCodeB(c)) {
          final cand = 1 + dp[i + 1][1];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = _valueInB(c);
            choiceStep[i][set] = 1;
            choiceNextSet[i][set] = 1;
            choiceShift[i][set] = false;
          }
        } else if (set == 2 && hasTwoDigits) {
          final cand = 1 + dp[i + 2][2];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = (c - 48) * 10 + (cu[i + 1] - 48);
            choiceStep[i][set] = 2;
            choiceNextSet[i][set] = 2;
            choiceShift[i][set] = false;
          }
        }

        // 2) SHIFT (98) for a single character between A and B.
        if (set == 0 && _canCodeB(c)) {
          final cand = 2 + dp[i + 1][0];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = _valueInB(c);
            choiceStep[i][set] = 1;
            choiceNextSet[i][set] = 0;
            choiceShift[i][set] = true;
          }
        } else if (set == 1 && _canCodeA(c)) {
          final cand = 2 + dp[i + 1][1];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = _valueInA(c);
            choiceStep[i][set] = 1;
            choiceNextSet[i][set] = 1;
            choiceShift[i][set] = true;
          }
        }

        // 3) Switch code set and immediately consume at i.
        if (set != 2 && hasTwoDigits) {
          final cand = 2 + dp[i + 2][2];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = (c - 48) * 10 + (cu[i + 1] - 48);
            choiceStep[i][set] = 2;
            choiceNextSet[i][set] = 2;
            choiceShift[i][set] = false;
          }
        }
        if (set != 1 && _canCodeB(c)) {
          final cand = 2 + dp[i + 1][1];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = _valueInB(c);
            choiceStep[i][set] = 1;
            choiceNextSet[i][set] = 1;
            choiceShift[i][set] = false;
          }
        }
        if (set != 0 && _canCodeA(c)) {
          final cand = 2 + dp[i + 1][0];
          if (cand < best) {
            best = cand;
            choiceCode[i][set] = _valueInA(c);
            choiceStep[i][set] = 1;
            choiceNextSet[i][set] = 0;
            choiceShift[i][set] = false;
          }
        }
        dp[i][set] = best;
      }
    }

    // Pick best initial set (prefer Code B, then C, then A on ties).
    var curSet = 1;
    var bestTotal = dp[0][1];
    if (dp[0][2] < bestTotal) {
      bestTotal = dp[0][2];
      curSet = 2;
    }
    if (dp[0][0] < bestTotal) {
      curSet = 0;
    }

    final symbols = <int>[
      curSet == 0 ? 103 : (curSet == 1 ? 104 : 105),
    ];
    var pos = 0;
    while (pos < n) {
      final isShift = choiceShift[pos][curSet];
      final nextSet = choiceNextSet[pos][curSet];
      final code = choiceCode[pos][curSet];
      final step = choiceStep[pos][curSet];
      if (isShift) {
        symbols.add(98);
      } else if (nextSet != curSet) {
        symbols.add(nextSet == 0 ? 101 : (nextSet == 1 ? 100 : 99));
      }
      symbols.add(code);
      pos += step;
      curSet = nextSet;
    }

    var checksum = symbols[0];
    for (var i = 1; i < symbols.length; i++) {
      checksum += i * symbols[i];
    }
    symbols.add(checksum % 103);
    symbols.add(106); // Stop pattern

    final buf = StringBuffer();
    for (final sym in symbols) {
      final pat = _code128Patterns[sym];
      for (var k = 0; k < pat.length; k++) {
        final isBar = k.isEven;
        final w = pat.codeUnitAt(k) - 48;
        buf.write((isBar ? '1' : '0') * w);
      }
    }

    return EncodedBarcode(
      format: YomiBarcodeFormat.code128,
      input: s,
      normalizedData: s,
      modules: buf.toString(),
      quietZoneLeft: 10,
      quietZoneRight: 10,
    );
  }
}

/// CustomPainter rendering an [EncodedBarcode] onto a crisp white background
/// with anti-alias-free black bars and human-readable digits underneath.
class YomiBarcodePainter extends CustomPainter {
  final EncodedBarcode barcode;
  final Color barColor;
  final Color backgroundColor;
  final bool showText;

  const YomiBarcodePainter(
    this.barcode, {
    this.barColor = Colors.black,
    this.backgroundColor = Colors.white,
    this.showText = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final bgPaint = Paint()..color = backgroundColor;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final totalModules =
        barcode.quietZoneLeft + barcode.moduleCount + barcode.quietZoneRight;
    if (totalModules <= 0) return;

    final moduleW = size.width / totalModules;
    final textBandH = showText ? math.min(24.0, size.height * 0.24) : 0.0;
    const topPad = 4.0;
    final bottomPad = showText ? 2.0 : 4.0;
    final barH = math.max(12.0, size.height - topPad - textBandH - bottomPad);
    final guardExtra = showText ? textBandH * 0.42 : 0.0;

    final barPaint = Paint()
      ..color = barColor
      ..isAntiAlias = false
      ..style = PaintingStyle.fill;

    final mods = barcode.modules;
    final guards = barcode.guardIndices;
    var i = 0;
    while (i < mods.length) {
      if (mods.codeUnitAt(i) != 49) {
        i++;
        continue;
      }
      final isGuard = guards.contains(i);
      var j = i + 1;
      while (j < mods.length &&
          mods.codeUnitAt(j) == 49 &&
          guards.contains(j) == isGuard) {
        j++;
      }
      final left = (barcode.quietZoneLeft + i) * moduleW;
      final right = (barcode.quietZoneLeft + j) * moduleW;
      final h = isGuard ? barH + guardExtra : barH;
      canvas.drawRect(Rect.fromLTWH(left, topPad, right - left, h), barPaint);
      i = j;
    }

    if (showText) {
      _paintText(canvas, size, moduleW, topPad + barH + 3.0, textBandH);
    }
  }

  void _paintText(
    Canvas canvas,
    Size size,
    double moduleW,
    double textTop,
    double textBandH,
  ) {
    final fontSize = math.max(10.0, math.min(14.5, textBandH * 0.72));
    final text = barcode.normalizedData;
    final qLeft = barcode.quietZoneLeft;

    if (barcode.format == YomiBarcodeFormat.ean13 && text.length == 13) {
      _drawCentered(
        canvas,
        text[0],
        (qLeft * 0.52) * moduleW,
        textTop,
        fontSize,
      );
      for (var i = 0; i < 6; i++) {
        _drawCentered(
          canvas,
          text[i + 1],
          (qLeft + 3 + i * 7 + 3.5) * moduleW,
          textTop,
          fontSize,
        );
      }
      for (var i = 0; i < 6; i++) {
        _drawCentered(
          canvas,
          text[i + 7],
          (qLeft + 50 + i * 7 + 3.5) * moduleW,
          textTop,
          fontSize,
        );
      }
      return;
    }

    if (barcode.format == YomiBarcodeFormat.upca && text.length == 12) {
      final smallSize = fontSize * 0.84;
      final smallTop = textTop + (fontSize - smallSize) * 0.35;
      _drawCentered(
        canvas,
        text[0],
        (qLeft * 0.5) * moduleW,
        smallTop,
        smallSize,
      );
      for (var i = 0; i < 5; i++) {
        _drawCentered(
          canvas,
          text[i + 1],
          (qLeft + 10 + i * 7 + 3.5) * moduleW,
          textTop,
          fontSize,
        );
      }
      for (var i = 0; i < 5; i++) {
        _drawCentered(
          canvas,
          text[i + 6],
          (qLeft + 50 + i * 7 + 3.5) * moduleW,
          textTop,
          fontSize,
        );
      }
      _drawCentered(
        canvas,
        text[11],
        (qLeft + 95 + barcode.quietZoneRight * 0.5) * moduleW,
        smallTop,
        smallSize,
      );
      return;
    }

    final maxW = math.max(40.0, barcode.moduleCount * moduleW);
    final centerX = (qLeft + barcode.moduleCount / 2.0) * moduleW;
    _drawCentered(
      canvas,
      text,
      centerX,
      textTop,
      fontSize,
      maxWidth: maxW,
      letterSpacing: 1.1,
    );
  }

  void _drawCentered(
    Canvas canvas,
    String text,
    double centerX,
    double topY,
    double fontSize, {
    double? maxWidth,
    double? letterSpacing,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: barColor,
          fontSize: fontSize,
          fontWeight: FontWeight.w500,
          letterSpacing: letterSpacing,
          fontFamily: 'monospace',
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: maxWidth != null ? '…' : null,
    )..layout(maxWidth: maxWidth ?? double.infinity);

    final dx = centerX - tp.width / 2.0;
    tp.paint(canvas, Offset(dx, topY));
  }

  @override
  bool shouldRepaint(covariant YomiBarcodePainter oldDelegate) {
    return oldDelegate.barcode.modules != barcode.modules ||
        oldDelegate.barcode.format != barcode.format ||
        oldDelegate.barColor != barColor ||
        oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.showText != showText;
  }
}
