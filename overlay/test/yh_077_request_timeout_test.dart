import 'package:flutter_test/flutter_test.dart';
import 'package:mangayomi/services/http/rhttp/src/model/settings.dart';

void main() {
  const nine = Duration(seconds: 9), fifteen = Duration(seconds: 15);

  test('the total limit reaches the network layer', () {
    final both = const ClientSettings(
      timeout: nine,
      timeoutSettings: TimeoutSettings(connectTimeout: fifteen),
    ).toRustType().timeoutSettings!;
    expect(both.timeout, nine);
    expect(both.connectTimeout, fifteen);
    expect(
      const ClientSettings(timeout: nine).toRustType().timeoutSettings!.timeout,
      nine,
    );
  });

  test('the closer one wins, and none stays none', () {
    expect(
      const ClientSettings(
        timeout: nine,
        timeoutSettings: TimeoutSettings(timeout: fifteen),
      ).toRustType().timeoutSettings!.timeout,
      fifteen,
    );
    expect(const ClientSettings().toRustType().timeoutSettings, isNull);
    expect(
      const ClientSettings(
        timeoutSettings: TimeoutSettings(connectTimeout: fifteen),
      ).toRustType().timeoutSettings!.timeout,
      isNull,
    );
  });
}
