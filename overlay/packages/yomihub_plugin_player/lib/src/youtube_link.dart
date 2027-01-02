final _videoIdPattern = RegExp(r'^[\w-]{11}$');

bool _isYoutubeHost(String host) {
  final h = host.toLowerCase();
  return h == 'youtube.com' ||
      h.endsWith('.youtube.com') ||
      h == 'youtube-nocookie.com' ||
      h.endsWith('.youtube-nocookie.com');
}

bool _isYoutuBeHost(String host) {
  final h = host.toLowerCase();
  return h == 'youtu.be' || h == 'www.youtu.be';
}

Map<String, String> _safeQueryParameters(Uri uri) {
  try {
    return uri.queryParameters;
  } catch (_) {
    final out = <String, String>{};
    for (final part in uri.query.split('&')) {
      if (part.isEmpty) continue;
      final eq = part.indexOf('=');
      final rawKey = eq >= 0 ? part.substring(0, eq) : part;
      final rawVal = eq >= 0 ? part.substring(eq + 1) : '';
      String decode(String s) {
        try {
          return Uri.decodeQueryComponent(s);
        } catch (_) {
          return s;
        }
      }
      final key = decode(rawKey);
      if (key.isNotEmpty) out[key] = decode(rawVal);
    }
    return out;
  }
}

/// The YouTube page of an episode, opened at [at]; null for any other site.
///
/// YouTube's servers refuse the rest of a video after about a minute to players
/// that are not its own (12/2026), so the episode goes on in its web player.
String? youtubeWatchUrl(String? episodeUrl, Duration at) {
  final raw = episodeUrl?.trim();
  if (raw == null || raw.isEmpty) return null;
  final uri = Uri.tryParse(raw);
  if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https')) {
    return null;
  }
  final params = _safeQueryParameters(uri);
  final segs = uri.pathSegments;
  String? id;
  if (_isYoutuBeHost(uri.host)) {
    if (segs.isNotEmpty) id = segs.first;
  } else if (_isYoutubeHost(uri.host)) {
    if (uri.path == '/watch') {
      id = params['v'];
    } else if (segs.length >= 2 &&
        (segs[0] == 'shorts' || segs[0] == 'live' || segs[0] == 'embed')) {
      final candidate = segs[1];
      if (!(segs[0] == 'embed' &&
          (candidate == 'videoseries' || candidate == 'live_stream'))) {
        id = candidate;
      }
    }
  }
  if (id == null || !_videoIdPattern.hasMatch(id)) return null;
  final buf = StringBuffer('https://www.youtube.com/watch?v=$id');
  final list = params['list'];
  if (list != null && list.isNotEmpty) {
    buf.write('&list=${Uri.encodeQueryComponent(list)}');
  }
  if (at.inSeconds > 0) {
    buf.write('&t=${at.inSeconds}s');
  } else {
    final t = params['t'];
    if (t != null && t.isNotEmpty) {
      buf.write('&t=${Uri.encodeQueryComponent(t)}');
    }
  }
  return buf.toString();
}

/// The page the web player opens. YouTube's embedded page wants to be inside a
/// web site: opened on its own it only shows "Error 153", and some owners do
/// not allow it at all. The normal page plays (0.7.5).
String webPlayerPage(String url) {
  final uri = Uri.tryParse(url.trim());
  if (uri == null ||
      !(uri.scheme == 'http' || uri.scheme == 'https') ||
      !_isYoutubeHost(uri.host)) {
    return url;
  }
  final segs = uri.pathSegments;
  if (segs.length < 2 ||
      segs[0] != 'embed' ||
      segs[1] == 'videoseries' ||
      segs[1] == 'live_stream') {
    return url;
  }
  final params = _safeQueryParameters(uri);
  final start = int.tryParse(params['start'] ?? '');
  return youtubeWatchUrl(
        url,
        Duration(seconds: start != null && start > 0 ? start : 0),
      ) ??
      url;
}
