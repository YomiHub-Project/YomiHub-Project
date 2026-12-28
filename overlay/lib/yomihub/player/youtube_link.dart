/// The YouTube page of an episode, opened at [at]; null for any other site.
///
/// YouTube's servers refuse the rest of a video after about a minute to players
/// that are not its own (12/2026), so the episode goes on in its web player.
String? youtubeWatchUrl(String? episodeUrl, Duration at) {
  final id = RegExp(
    r'(?:youtube(?:-nocookie)?\.com/(?:watch\?(?:[^#]*&)?v=|shorts/|live/|embed/)|youtu\.be/)([\w-]{11})',
  ).firstMatch(episodeUrl ?? '')?.group(1);
  if (id == null) return null;
  final t = at.inSeconds > 0 ? '&t=${at.inSeconds}s' : '';
  return 'https://www.youtube.com/watch?v=$id$t';
}

/// The page the web player opens. YouTube's embedded page wants to be inside a
/// web site: opened on its own it only shows "Error 153", and some owners do
/// not allow it at all. The normal page plays (0.7.5).
String webPlayerPage(String url) {
  if (!RegExp(r'youtube(?:-nocookie)?\.com/embed/(?!videoseries|live_stream)').hasMatch(url)) return url;
  final start = int.tryParse(Uri.tryParse(url)?.queryParameters['start'] ?? '');
  return youtubeWatchUrl(url, Duration(seconds: start ?? 0)) ?? url;
}
