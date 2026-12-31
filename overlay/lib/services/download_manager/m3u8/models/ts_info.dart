import 'dart:typed_data';

class TsInfo {
  final String name;
  final String url;

  /// 0.7.6: part of a bigger file (`#EXT-X-BYTERANGE`, DASH), both ends
  /// included; null = the whole address.
  final int? rangeStart;
  final int? rangeEnd;

  /// AES-128 key of this very segment. A playlist may change it on the way.
  final Uint8List? key;
  final Uint8List? iv;

  TsInfo(
    this.name,
    this.url, {
    this.rangeStart,
    this.rangeEnd,
    this.key,
    this.iv,
  });

  TsInfo withUrl(String url) => TsInfo(
    name,
    url,
    rangeStart: rangeStart,
    rangeEnd: rangeEnd,
    key: key,
    iv: iv,
  );

  @override
  String toString() => 'TsInfo(name: $name, url: $url)';
}
