/// YomiHub plugin – Google Play Books (reader hub, search, wishlist and
/// open-source directory).
///
/// Nothing here imports the app; what it needs from it goes through
/// [PlayBooksHost], set once at startup with [PlayBooksHostRegistry].
library;

export 'src/play_books_host.dart' hide tr;
export 'src/play_books_screen.dart';
export 'src/playbooks_settings_screen.dart';
export 'src/playbooks_toggle.dart';
