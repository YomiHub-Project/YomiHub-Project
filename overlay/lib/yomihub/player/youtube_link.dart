/// The YouTube page of an episode, opened at [at]; null for any other site.
///
/// YouTube's servers refuse the rest of a video after about a minute to players
/// that are not its own (12/2026), so the episode goes on in its web player.
String? youtubeWatchUrl(String? episodeUrl, Duration at) {
  final id = RegExp(
    r'(?:youtube\.com/(?:watch\?(?:[^#]*&)?v=|shorts/|live/|embed/)|youtu\.be/)([\w-]{11})',
  ).firstMatch(episodeUrl ?? '')?.group(1);
  if (id == null) return null;
  final t = at.inSeconds > 0 ? '&t=${at.inSeconds}s' : '';
  return 'https://www.youtube.com/watch?v=$id$t';
}
