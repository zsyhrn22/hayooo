/// Comparison only. Never use the normalized text for display.
String normalizeWord(String word) =>
    word.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
