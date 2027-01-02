// YomiHub 0.7.7 (r10 S) – FC #24: sanitize uploaded filenames in YomiLanShare.
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/share/lan_share.dart';

void main() {
  const ts = 1700000000000;

  test('falls back for null, empty, whitespace, and dot-only names', () {
    expect(YomiLanShare.sanitizeUploadName(null, nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('', nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('   ', nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('.', nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('..', nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('... ', nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('dir/sub/..', nowMs: ts), 'tep_$ts');
    expect(YomiLanShare.sanitizeUploadName('dir/sub/', nowMs: ts), 'tep_$ts');
  });

  test('strips POSIX and Windows directory prefixes and illegal characters', () {
    expect(
      YomiLanShare.sanitizeUploadName('../../etc/passwd', nowMs: ts),
      'passwd',
    );
    expect(
      YomiLanShare.sanitizeUploadName(r'C:\Users\demo\file.pdf', nowMs: ts),
      'file.pdf',
    );
    expect(
      YomiLanShare.sanitizeUploadName('a:b*c?d<e>f|g\x00.png', nowMs: ts),
      'a_b_c_d_e_f_g_.png',
    );
  });

  test('keeps valid Unicode names and trims trailing dots or spaces', () {
    expect(
      YomiLanShare.sanitizeUploadName('Tập 1 - Truyện tranh.epub', nowMs: ts),
      'Tập 1 - Truyện tranh.epub',
    );
    expect(
      YomiLanShare.sanitizeUploadName('backup.yomihub.  ', nowMs: ts),
      'backup.yomihub',
    );
    expect(
      YomiLanShare.sanitizeUploadName('.hidden', nowMs: ts),
      '.hidden',
    );
  });
}
