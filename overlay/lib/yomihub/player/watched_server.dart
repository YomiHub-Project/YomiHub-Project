import 'package:mangayomi/models/video.dart';
import 'package:mangayomi/yomihub/player/web_stream.dart';

/// 0.7.7: the server each episode was last watched on. "Download" in the
/// player keeps what is on the screen; it used to take whichever server was
/// easiest, so a film watched in the site's own player came down as a 360p
/// copy of another site.
class YhWatchedServer {
  YhWatchedServer._();

  static final _last = <int, ({String url, String? page, String quality})>{};

  static void note(int? episode, String? url, String? quality) {
    if (episode == null || url == null || url.isEmpty) return;
    if (_last.length > 200) _last.remove(_last.keys.first);
    _last[episode] = (
      url: url,
      page: YomiWebStream.pageOfFilm(url),
      quality: quality ?? '',
    );
  }

  /// That server in the list of a later request: addresses with a token change,
  /// so a name that only one server has will do as well.
  static Video? among(int? episode, List<Video> servers) {
    final w = _last[episode];
    if (w == null) return null;
    bool onPage(Video v) => v.url.startsWith(YomiWebStream.prefix);
    for (final v in servers) {
      if (v.url == w.url || v.originalUrl == w.url) return v;
    }
    if (w.page != null) {
      for (final v in servers) {
        if (onPage(v) && YomiWebStream.pageOf(v) == w.page) return v;
      }
    }
    final named = [
      for (final v in servers)
        if (w.quality.isNotEmpty && v.quality == w.quality) v,
    ];
    return named.length == 1 ? named.single : null;
  }
}
