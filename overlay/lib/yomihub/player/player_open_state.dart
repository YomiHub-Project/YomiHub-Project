// YomiHub 0.7.2 – việc tồn 0.7.1 (Windows 13/12 16:39, Note 9 15:15):
// lần mở phim ĐẦU qua proxy cục bộ `127.0.0.1/yh_hls` có thể báo
// "Failed to open http://127.0.0.1:…/yh_hls?u=…" (máy chủ proxy/DoH chưa sẵn
// sàng hoặc mpv hết giờ mở) – trình phát đứng vòng quay mãi, không thử lại;
// mở lại tập thì phát được. Nay:
//  * lỗi mở qua proxy cục bộ → tự thử lại 1 lần sau 1,2 s (mỗi lần mở tập);
//  * khi đã hết cách (hết máy chủ / không tự đổi máy chủ) → ẩn vòng quay, hiện
//    khung "Không phát được video" với nút Thử lại / Đổi máy chủ.
import 'package:flutter/material.dart';
import 'package:mangayomi/modules/widgets/custom_extended_image_provider.dart'
    show isDeviceOnline;
import 'package:mangayomi/yomihub/i18n/yomi_tr.dart';

class YhPlayerOpenState {
  YhPlayerOpenState._();

  /// true = mở video thất bại, không còn đang thử → ẩn vòng quay đệm.
  static final ValueNotifier<bool> failed = ValueNotifier<bool>(false);

  /// Gắn bởi AnimePlayerView đang mở.
  static VoidCallback? retry;
  static VoidCallback? nextServer;

  /// The film comes from the internet, not from a file on the device.
  static bool fromNetwork = false;

  /// 0.7.4: a late error of the previous server left "Không phát được video"
  /// over a film that was playing. A picture that has moved forward for a second
  /// is proof enough; a jump or a reset to 0 is not.
  static void clearWhilePlaying({
    required Duration from,
    required Duration to,
    required Duration running,
  }) {
    if (!failed.value || running < const Duration(seconds: 1)) return;
    final step = to - from;
    if (step > Duration.zero && step < const Duration(seconds: 2)) {
      failed.value = false;
    }
  }

  /// Clears static callbacks and sticky failure state when the player closes.
  static void reset() {
    failed.value = false;
    retry = null;
    nextServer = null;
    fromNetwork = false;
  }

  /// [message] with each URL cut down to its host and the numbers dropped, so
  /// a stream whose every segment fails is logged once, not twice a second.
  static String errorKind(String message) => message
      .replaceAllMapped(
        RegExp(r'https?://([^/\s?#]+)\S*'),
        (m) => m.group(1)!,
      )
      .replaceAll(RegExp(r'\d+'), '#');

  /// Lỗi mpv/ffmpeg khi mở URL proxy cục bộ của YomiHub
  /// (yh_hls / yh_seg / yh_h2 / yh_chunk), kể cả mã lỗi Windows Winsock.
  static bool isLocalProxyOpenFailure(String message) {
    final m = message.toLowerCase();
    final isLoopback = m.contains('127.0.0.1') ||
        m.contains('localhost') ||
        m.contains('::1');
    final isYhProxy = m.contains('/yh_hls') ||
        m.contains('/yh_seg') ||
        m.contains('/yh_h2') ||
        m.contains('/yh_chunk');
    final isOpenFailure = m.contains('failed to open') ||
        m.contains('error opening') ||
        m.contains('cannot open') ||
        m.contains('connection refused') ||
        m.contains('connection reset') ||
        m.contains('timed out') ||
        m.contains('tcp:') ||
        m.contains('ffurl_open') ||
        m.contains('ffurl_connect') ||
        m.contains('http error 502') ||
        m.contains('http error 503') ||
        m.contains('http error 504') ||
        m.contains('server returned 5xx') ||
        m.contains('10061') ||
        m.contains('10054');
    return isLoopback && isYhProxy && isOpenFailure;
  }
}

/// Khung thay vòng quay khi mở video thất bại.
class YhPlayerOpenFailedView extends StatelessWidget {
  const YhPlayerOpenFailedView({super.key, this.online});

  /// Null: as the system says.
  final bool? online;

  @override
  Widget build(BuildContext context) {
    const white = Color(0xFFFFFFFF);
    final offline =
        YhPlayerOpenState.fromNetwork && !(online ?? isDeviceOnline);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xAA000000),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: white, size: 36),
          const SizedBox(height: 8),
          Text(
            offline
                ? tr('Không có mạng, và tập này chưa được tải về máy')
                : tr('Không phát được video'),
            textAlign: TextAlign.center,
            style: const TextStyle(color: white, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            tr('Xem chi tiết ở nút Thông báo (quả chuông)'),
            style: const TextStyle(color: Color(0xCCFFFFFF), fontSize: 12),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.icon(
                // The panel is black in every theme: a theme colour can vanish.
                style: FilledButton.styleFrom(
                  backgroundColor: white,
                  foregroundColor: const Color(0xFF000000),
                ),
                autofocus: true,
                onPressed: YhPlayerOpenState.retry,
                icon: const Icon(Icons.refresh),
                label: Text(tr('Thử lại')),
              ),
              if (YhPlayerOpenState.nextServer != null)
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: white),
                  onPressed: YhPlayerOpenState.nextServer,
                  icon: const Icon(Icons.dns_outlined),
                  label: Text(tr('Đổi máy chủ')),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
