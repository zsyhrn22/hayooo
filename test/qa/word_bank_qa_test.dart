import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/assets/app_assets.dart';

void main() {
  test('word bank has 10 categories and 1000 unique valid pairs', () {
    final raw = File(AppAssets.wordBank).readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    expect(json['version'], 2);

    final categories = json['categories'] as List<dynamic>;
    expect(categories.length, 10);

    var freeCount = 0;
    var premiumCount = 0;
    final seenIds = <String>{};
    final seenPairs = <String>{};
    const validLevels = {'Mudah', 'Sedang', 'Sulit'};

    for (final item in categories) {
      final cat = item as Map<String, dynamic>;
      final access = cat['access'] as String;
      final pairs = cat['pairs'] as List<dynamic>;
      expect(pairs.length, 100, reason: 'Category ${cat['id']} must have 100');
      expect(access == 'free' || access == 'premium', isTrue);

      for (final rawPair in pairs) {
        final pair = rawPair as Map<String, dynamic>;
        final id = pair['id'] as String;
        final a = (pair['wordA'] as String).trim();
        final b = (pair['wordB'] as String).trim();
        final level = pair['difficulty'] as String;

        expect(seenIds.add(id), isTrue, reason: 'Duplicate ID: $id');
        expect(a, isNotEmpty);
        expect(b, isNotEmpty);
        expect(a.toLowerCase(), isNot(equals(b.toLowerCase())));
        expect(validLevels.contains(level), isTrue, reason: 'Level: $level');
        expect(a.length, lessThanOrEqualTo(36));
        expect(b.length, lessThanOrEqualTo(36));

        final normA = a.replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
        final normB = b.replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
        final key = normA.compareTo(normB) <= 0
            ? '$normA|$normB'
            : '$normB|$normA';
        expect(
          seenPairs.add(key),
          isTrue,
          reason: 'Duplicate pair across bank: $key',
        );

        if (access == 'free') {
          freeCount++;
        } else {
          premiumCount++;
        }
      }
    }

    expect(freeCount, 600);
    expect(premiumCount, 400);
  });
}
