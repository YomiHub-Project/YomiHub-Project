/// YomiHub plugin – Tủ Sách Cá Nhân (personal bookshelf).
///
/// Nothing here imports the app; what it needs from it goes through
/// [BookshelfHost], set once at startup with [BookshelfHostRegistry].
library;

export 'src/bookshelf_cover_match.dart';
export 'src/bookshelf_feed.dart';
export 'src/bookshelf_host.dart' hide tr;
export 'src/bookshelf_logic.dart';
export 'src/bookshelf_models.dart';
export 'src/bookshelf_publishers.dart';
export 'src/bookshelf_store.dart';
export 'src/ui/bookshelf_dialogs.dart';
export 'src/ui/bookshelf_feed_ui.dart';
export 'src/ui/bookshelf_home_screen.dart';
export 'src/ui/bookshelf_scan_screen.dart';
export 'src/ui/bookshelf_series_screen.dart';
