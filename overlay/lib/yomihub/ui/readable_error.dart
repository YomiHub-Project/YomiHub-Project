/// Text of an error as shown to the person. An extension's own message reaches
/// the app wrapped by the script engine: a leading "Error: chap: " and trailing
/// "at run (<eval>:12:13809)" lines. The log keeps the full text; on screen
/// only the sentence written for the reader is useful.
String readableError(Object? error) {
  final full = (error ?? '').toString().trim();
  final lines = full
      .split('\n')
      .where((l) => !_frame.hasMatch(l))
      .join('\n')
      .trim();
  final text = lines.replaceFirst(_prefix, '').trim();
  return text.isEmpty ? full : text;
}

// "at run (<eval>:12:13809)", "at <anonymous> (<input>:3)", "at native"
final _frame = RegExp(r'^\s*at\s+(?:(?:async|new)\s+)?(?:\S+\s+)?\(?(?:<[^>]+>|native)[^)]*\)?\s*$');

// "Exception: ", "Error: ", then the script's entry point: "chap: ", "toc: "…
final _prefix = RegExp(
  r'^(?:(?:Exception|Error|JSError|JsError)\s*:\s*)+'
  r'(?:(?:chap|toc|detail|search|home|page|gen|genre|track)\s*:\s*)?',
);
