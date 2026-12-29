import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/assets/app_assets.dart';
import 'package:hayooo/features/game/data/asset_json_word_bank.dart';
import 'package:hayooo/features/game/domain/types.dart';
import 'package:mocktail/mocktail.dart';

class _Bundle extends Mock implements AssetBundle;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('real asset retains spelling, difficulty and 600/400 split', () async {
    final bank = await AssetJsonWordBank().readBundle();
    expect(bank.version, 2);
    expect(bank.categories, hasLength(10));
    expect(bank.pairs, hasLength(1000));
    expect(bank.categories.where((c) => c.premium), hasLength(4));
    for (final c in bank.categories) {
      expect(bank.eligiblePairs({c.id}), hasLength(100));
    }
    expect(bank.pairs.first.a, 'Kopi');
    expect(bank.pairs.first.b, 'Teh');
    expect(bank.pairs.first.level, Level.sedang);
  });

  test(
    'rejects bad counts, type, access, IDs, difficulty and normalized pairs',
    () async {
      final raw = await rootBundle.loadString(AppAssets.wordBank);
      final bundle = _Bundle();
      final reader = AssetJsonWordBank(bundle: bundle);
      Future<void> rejects(String value) async {
        when(() => bundle.loadString(AppAssets.wordBank))
            .thenAnswer((_) async => value);
        await expectLater(reader.readBundle(), throwsFormatException);
      }

      await rejects('{"version":');
      await rejects('{"version": [1]}');
      await rejects(raw.replaceFirst('"free"', '"premium"'));
      await rejects(raw.replaceFirst('"Sedang"', '"Unknown"'));
      await rejects(raw.replaceFirst('"mm-002"', '"mm-001"'));
      await rejects(raw.replaceFirst('"Teh"', '"  kOPI "'));
      await rejects(raw.replaceFirst('"Kopi"', '"   "'));
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final categories = (json['categories'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      final first = categories.first['pairs'] as List<dynamic>;
      final last = categories.last['pairs'] as List<dynamic>;
      (last.first as Map<String, dynamic>)
        ..['wordA'] = ' mIE   ayam '
        ..['wordB'] = 'BAKSO';
      await rejects(jsonEncode(json));
      await rejects(
        jsonEncode({
          'version': 2,
          'categories': [categories.first],
        }),
      );
      (last.first as Map<String, dynamic>)['wordA'] = 'Unique';
      first.removeLast();
      await rejects(jsonEncode(json));
    },
  );
}
