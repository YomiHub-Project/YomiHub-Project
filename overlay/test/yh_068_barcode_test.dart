import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/qr/barcode_encoder.dart';

void main() {
  group('YomiHub 0.6.8 Barcode Encoder', () {
    const sampleEan13Modules =
        '101' // start guard
        '0001011' // 9 (L)
        '0100111' // 0 (G)
        '0110011' // 1 (G)
        '0010011' // 2 (L)
        '0111101' // 3 (L)
        '0011101' // 4 (G)
        '01010' // center guard
        '1100110' // 1 (R)
        '1101100' // 2 (R)
        '1000010' // 3 (R)
        '1011100' // 4 (R)
        '1001110' // 5 (R)
        '1000100' // 7 (R)
        '101'; // end guard

    test('EAN-13 encodes 5901234123457 into exact 95-module GS1 pattern', () {
      final from13 = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.ean13,
        '5901234123457',
      );
      expect(from13.normalizedData, '5901234123457');
      expect(from13.moduleCount, 95);
      expect(from13.modules, sampleEan13Modules);

      final from12 = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.ean13,
        '590123412345',
      );
      expect(from12.normalizedData, '5901234123457');
      expect(from12.modules, sampleEan13Modules);
      expect(YomiBarcodeEncoder.computeEan13CheckDigit('590123412345'), 7);
    });

    test('EAN-13 rejects invalid check digit, wrong length, and non-digits', () {
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.ean13, '5901234123458'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.ean13, '5901234123450'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.ean13, '12345'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.ean13, '59012341234A7'),
        throwsA(isA<BarcodeValidationException>()),
      );
    });

    test('UPC-A computes check digit and produces 95-module pattern', () {
      final from11 = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.upca,
        '03600029145',
      );
      expect(from11.normalizedData, '036000291452');
      expect(from11.moduleCount, 95);
      expect(from11.modules.startsWith('101'), isTrue);
      expect(from11.modules.substring(45, 50), '01010');
      expect(from11.modules.endsWith('101'), isTrue);

      final from12 = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.upca,
        '036000291452',
      );
      expect(from12.modules, from11.modules);

      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.upca, '036000291453'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.upca, '0360002914'),
        throwsA(isA<BarcodeValidationException>()),
      );
    });

    test('Code 128 optimizes numeric runs with Code C and handles ASCII', () {
      // "123456" -> Start C (105) + 12 + 34 + 56 + check (44) + Stop (106)
      // Total symbols: 5 * 11 + 13 = 68 modules.
      final numeric = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.code128,
        '123456',
      );
      expect(numeric.moduleCount, 68);
      // Start C = 211232 => 11010011100
      expect(numeric.modules.startsWith('11010011100'), isTrue);
      // Stop = 2331112 => 1100011101011
      expect(numeric.modules.endsWith('1100011101011'), isTrue);

      final mixed = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.code128,
        'YomiHub-068',
      );
      expect(mixed.modules.endsWith('1100011101011'), isTrue);
      expect(mixed.moduleCount, greaterThan(68));

      final withControl = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.code128,
        'A\nB',
      );
      expect(withControl.modules.endsWith('1100011101011'), isTrue);

      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.code128, 'Tiếng Việt'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.code128, '   '),
        throwsA(isA<BarcodeValidationException>()),
      );
    });

    test('Code 39 wraps with * start/stop and validates charset', () {
      final res = YomiBarcodeEncoder.encode(
        YomiBarcodeFormat.code39,
        'CODE-39',
      );
      // '*' pattern: nwnnwnwnn => 1 000 1 0 111 0 111 0 1 (15 modules)
      const star = '100010111011101';
      expect(res.modules.startsWith(star), isTrue);
      expect(res.modules.endsWith(star), isTrue);
      // 7 data chars + 2 delimiters = 9 chars * 15 + 8 inter-char gaps = 143
      expect(res.moduleCount, 143);

      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.code39, 'code39'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.code39, '*ABC*'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.code39, 'A@B'),
        throwsA(isA<BarcodeValidationException>()),
      );
    });

    test('ITF encodes even-length digits and rejects odd/non-digit inputs', () {
      final four = YomiBarcodeEncoder.encode(YomiBarcodeFormat.itf, '1234');
      expect(four.modules.startsWith('1010'), isTrue);
      expect(four.modules.endsWith('11101'), isTrue);
      // 4 (start) + 2 pairs * 18 + 5 (stop) = 45 modules
      expect(four.moduleCount, 45);

      final two = YomiBarcodeEncoder.encode(YomiBarcodeFormat.itf, '00');
      expect(two.moduleCount, 27);

      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.itf, '123'),
        throwsA(isA<BarcodeValidationException>()),
      );
      expect(
        () => YomiBarcodeEncoder.encode(YomiBarcodeFormat.itf, '12A4'),
        throwsA(isA<BarcodeValidationException>()),
      );
    });

    testWidgets('YomiBarcodePainter renders all formats without errors', (
      tester,
    ) async {
      final samples = <YomiBarcodeFormat, String>{
        YomiBarcodeFormat.code128: 'YomiHub-068',
        YomiBarcodeFormat.ean13: '5901234123457',
        YomiBarcodeFormat.upca: '03600029145',
        YomiBarcodeFormat.code39: 'YOMIHUB-39',
        YomiBarcodeFormat.itf: '12345678',
      };
      for (final entry in samples.entries) {
        final encoded = YomiBarcodeEncoder.encode(entry.key, entry.value);
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: CustomPaint(
                  size: const Size(320, 148),
                  painter: YomiBarcodePainter(encoded),
                ),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
