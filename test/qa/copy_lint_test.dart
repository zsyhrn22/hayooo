import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('player-facing copy obeys lexicon and forbids banned strings', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .toList();

    expect(files, isNotEmpty);

    final banned = <String, RegExp>{
      'vote/voting': RegExp(r'\bvot(?:e|ing|ed)\b', caseSensitive: false),
      'FLAG_SECURE': RegExp('FLAG_SECURE'),
      'eliminasi': RegExp(r'\beliminasi\b', caseSensitive: false),
      'tekan': RegExp(r'\btekan\b', caseSensitive: false),
      'klik': RegExp(r'\bklik\b', caseSensitive: false),
      'em dash': RegExp('—'),
    };
    final literalPattern = RegExp(
      r"'([^'\\]*(?:\\.[^'\\]*)*)'"
      '|'
      r'"([^"\\]*(?:\\.[^"\\]*)*)"',
    );

    for (final file in files) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trim();
        if (line.startsWith('//') ||
            line.startsWith('///') ||
            line.startsWith('import ') ||
            line.startsWith('export ') ||
            line.startsWith('part ')) {
          continue;
        }
        // Only inspect string literals on code lines.
        for (final match in literalPattern.allMatches(line)) {
          final lit = match.group(1) ?? match.group(2) ?? '';
          for (final entry in banned.entries) {
            expect(
              entry.value.hasMatch(lit),
              isFalse,
              reason: '${file.path}:${i + 1} hit ${entry.key}: "$lit"',
            );
          }
        }
      }
    }
  });
}
