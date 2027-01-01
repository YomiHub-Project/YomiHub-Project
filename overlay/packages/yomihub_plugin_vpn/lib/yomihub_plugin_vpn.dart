/// YomiHub plugin – pure-Dart VPN core.
///
/// Nothing here imports the app; what it needs from it goes through
/// [VpnCoreHost], set once at startup with [VpnCoreHostRegistry].
library;

export 'src/auto_tor.dart';
export 'src/tor_fallback.dart';
export 'src/vpn_core_host.dart' hide tr;
export 'src/vpn_state.dart';
export 'src/vpn_tunnel_core.dart';
