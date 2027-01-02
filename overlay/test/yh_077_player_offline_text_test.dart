// 0.7.7: the servers of an episode are remembered, so without a network the
// player opens and fails there; it must say that the network is missing.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/yomihub/player/player_open_state.dart';

void main() {
  tearDown(YhPlayerOpenState.reset);

  for (final (fromNetwork, online, offlineText) in [
    (true, false, true),
    (true, true, false),
    (false, false, false),
  ]) {
    testWidgets('from network $fromNetwork, online $online', (t) async {
      YhPlayerOpenState.fromNetwork = fromNetwork;
      await t.pumpWidget(
        MaterialApp(home: YhPlayerOpenFailedView(online: online)),
      );
      expect(
        find.text('Không có mạng, và tập này chưa được tải về máy'),
        offlineText ? findsOneWidget : findsNothing,
      );
      expect(
        find.text('Không phát được video'),
        offlineText ? findsNothing : findsOneWidget,
      );
    });
  }
}
