import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mangayomi/services/fetch_sources_list.dart';

void main() {
  test('extension code keeps its accents when the mirror names no charset', () {
    const name = 'Relay dự phòng';
    for (final type in [
      'application/javascript',
      'text/plain',
      'application/octet-stream',
      'text/plain; charset=utf-8',
    ]) {
      final r = http.Response.bytes(
        utf8.encode(name),
        200,
        headers: {'content-type': type},
      );
      expect(repoText(r), name, reason: type);
    }
  });
}
