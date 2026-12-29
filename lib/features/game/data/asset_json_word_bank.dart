import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/features/game/application/word_bank_repository.dart';
import 'package:hayooo/features/game/data/word_identity.dart';
import 'package:hayooo/features/game/domain/types.dart';

final class AssetJsonWordBank implements WordBankRepository {
  new({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  @override
  Future<WordBankBundle> readBundle() async {
    final raw = await _bundle.loadString(AppAssets.wordBank);
    try {
      return _parse(_require(jsonDecode(raw)));
    } on FormatException {
      // Do not propagate parser excerpts containing private words.
      throw const FormatException('Invalid word bank');
    }
  }

  static T _require<T>(Object? value) {
    if (value is! T) throw const FormatException();
    return value;
  }

  static String _text(Object? value) {
    if (value is! String || value.trim().isEmpty) throw const FormatException();
    return value;
  }

  static WordBankBundle _parse(Map<String, dynamic> json) {
    final version = _require<int>(json['version']);
    final entries = _require<List<dynamic>>(json['categories']);
    if (version < 1 || entries.length != 10) throw const FormatException();
    final categories = <Category>[];
    final pairs = <WordPair>[];
    final ids = <String>{};
    final positions = <int>{};
    final seen = <(String, String)>{};
    for (final entry in entries) {
      final item = _require<Map<String, dynamic>>(entry);
      final id = _text(item['id']).trim();
      final position = _require<int>(item['position']);
      final words = _require<List<dynamic>>(item['pairs']);
      if (!ids.add(id) || !positions.add(position) || words.length != 100) {
        throw const FormatException();
      }
      categories.add(
        Category(
          id: id,
          name: _text(item['name']),
          premium: switch (item['access']) {
            'free' => false,
            'premium' => true,
            _ => throw const FormatException(),
          },
          position: position,
        ),
      );
      for (final word in words) {
        final row = _require<Map<String, dynamic>>(word);
        final pair = WordPair(
          id: _text(row['id']).trim(),
          categoryId: id,
          a: _text(row['wordA']),
          b: _text(row['wordB']),
          level: switch (row['difficulty']) {
            'Mudah' => Level.mudah,
            'Sedang' => Level.sedang,
            'Sulit' => Level.sulit,
            _ => throw const FormatException(),
          },
        );
        final a = normalizeWord(pair.a);
        final b = normalizeWord(pair.b);
        if (!ids.add(pair.id) ||
            a == b ||
            !seen.add(a.compareTo(b) < 0 ? (a, b) : (b, a))) {
          throw const FormatException();
        }
        pairs.add(pair);
      }
    }
    if (categories.where((c) => c.premium).length != 4) {
      throw const FormatException();
    }
    return WordBankBundle(
      version: version,
      categories: categories..sort((a, b) => a.position.compareTo(b.position)),
      pairs: pairs,
    );
  }
}
