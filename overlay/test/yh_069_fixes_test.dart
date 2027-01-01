// YomiHub 0.6.9 – test các sửa tồn đọng 0.6.8.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/backup/foreign_path.dart';
import 'package:mangayomi/yomihub/library/library_chapter_stats.dart';

void main() {
  group('0.6.9 vị trí sao lưu của nền tảng khác', () {
    test('Windows: đường dẫn Android/Unix là của nền tảng khác', () {
      expect(isForeignPlatformPath('/storage/3730-6132/Backup & Sync/Mangayomi', windows: true), isTrue);
      expect(isForeignPlatformPath('/storage/emulated/0/YomiHub/backup', windows: true), isTrue);
      expect(isForeignPlatformPath(r'C:\Users\a\Documents\YomiHub\backup', windows: true), isFalse);
      expect(isForeignPlatformPath('D:/Backup', windows: true), isFalse);
      expect(isForeignPlatformPath(r'\\nas\share\backup', windows: true), isFalse);
      expect(isForeignPlatformPath('', windows: true), isFalse);
    });
    test('Android: đường dẫn ổ đĩa Windows là của nền tảng khác', () {
      expect(isForeignPlatformPath(r'D:\YomiHub\backup', windows: false), isTrue);
      expect(isForeignPlatformPath('/storage/emulated/0/YomiHub', windows: false), isFalse);
    });
  });

  group('0.6.9 thống kê huy hiệu Thư viện', () {
    test('đếm chưa đọc / đã tải theo mangaId', () {
      final st = LibraryChapterStats(
        total: LibraryChapterStats.countIds([1, 1, 1, 2]),
        read: LibraryChapterStats.countIds([1]),
        bookmarked: const {},
        downloaded: LibraryChapterStats.countForChapters([10, 11, 12, 13], [1, 1, 1, 2], {11, 13}),
      );
      expect(st.unreadOf(1), 2);
      expect(st.unreadOf(2), 1);
      expect(st.downloaded[1], 1);
      expect(st.downloaded[2], 1);
      expect(st.covers(3), isFalse);
    });
  });

  group('0.6.9 mã nguồn', () {
    String read(String p) => File(p).readAsStringSync();
    test('thẻ Thư viện không còn nạp entry.chapters để đếm chưa đọc', () {
      final badge = read('lib/modules/library/widgets/library_entry_utils.dart');
      expect(badge.contains('libraryUnreadCount('), isTrue);
      expect(badge.contains('entry.unreadChaptersCount(settings)'), isFalse);
      final grid = read('lib/modules/library/widgets/library_gridview_widget.dart');
      expect(grid.contains('entry.unreadChaptersCount(widget.settings)'), isFalse);
    });
    test('chip Tác giả đứng trước các chip lọc', () {
      final s = read('packages/yomihub_plugin_paper_bookcase/lib/src/ui/bookshelf_home_screen.dart');
      expect(s.indexOf("? tr('Tác giả')") < s.indexOf('for (final f in _ShelfFilter.values)'), isTrue);
    });
    test('Windows không còn chữ "bảng chia sẻ của Android" vô điều kiện', () {
      final s = read('lib/yomihub/cloud/cloud_backup_screen.dart');
      expect(s.contains("tr('Telegram, Zalo, TeraBox, Fshare, MediaFire, Gmail…')"), isTrue);
      expect(s.contains('Platform.isAndroid'), isTrue);
    });
    test('Xray Windows: chờ 25 s, thử lại, lỗi kèm chi tiết', () {
      final s = read('lib/yomihub/vpn/win/win_vpn.dart');
      expect(s.contains('Duration(seconds: 25)'), isTrue);
      expect(s.contains('attempt <= 2'), isTrue);
      expect(s.contains('tiến trình đã thoát sau'), isTrue);
    });
    test('mã vạch: Android lưu qua hộp thoại hệ thống, dự phòng Pictures/YomiHub', () {
      final s = read('lib/yomihub/qr/qr_screen.dart');
      expect(s.contains('/storage/emulated/0/Pictures/YomiHub'), isTrue);
      expect(s.contains("if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {\n        final res = await FilePicker.saveFile("), isFalse);
    });
  });
}
