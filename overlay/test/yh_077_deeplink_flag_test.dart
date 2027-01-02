import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Flutter looks the flag up in the activity's own meta-data. Anywhere else it
  // is ignored: the router then also receives yomihub://open?route=…, finds no
  // such page and goes back to the Library over the page app_links opened.
  test('flutter_deeplinking_enabled=false sits inside MainActivity', () {
    final xml = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    final activity = RegExp(r'<activity\b(?:(?!</activity>)[\s\S])*</activity>')
        .allMatches(xml)
        .map((m) => m.group(0)!)
        .firstWhere((a) => a.contains('android.app.shortcuts'));
    expect(activity, contains('.MainActivity"'));
    expect(
      activity,
      matches(RegExp(r'android:name="flutter_deeplinking_enabled"\s+android:value="false"')),
    );
    expect('flutter_deeplinking_enabled'.allMatches(xml).length, 1);
  });
}
