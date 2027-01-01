import 'package:flutter/material.dart';

import 'play_books_host.dart';

class YomiPlayBooks {
  static const route = '/playBooks';

  /// 0.5.9: never on the "YomiHub Android TV" build (or a TV device) – the
  /// TV APK has no Comic, Novel, Google Play Books or Booru.
  static bool get enabled =>
      !PlayBooksHostRegistry.current.isTv &&
      PlayBooksHostRegistry.current.getPref<bool>('playBooksEnabled', true);
}

class PlayBooksSettingTile extends StatelessWidget {
  const PlayBooksSettingTile({super.key});

  @override
  Widget build(BuildContext context) {
    return PlayBooksHostRegistry.current.buildWithEnabled(
      context,
      (ctx, on, setEnabled) => ListTile(
        leading: const Icon(Icons.auto_stories_outlined, color: Colors.blue),
        title: const Text('Google Play Books'),
        subtitle: Text(on
            ? tr('Đang bật – tích hợp 18 dự án mở và giao diện đọc sách Google Play Books')
            : tr('Đang tắt – ẩn toàn bộ chức năng Google Play Books')),
        // 0.5.7: the switch itself (before: only an arrow to another screen)
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              key: const ValueKey('playBooksSwitch'),
              value: on,
              onChanged: setEnabled,
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 14),
          ],
        ),
        onTap: () => PlayBooksHostRegistry.current.openSettings(ctx),
      ),
    );
  }
}
