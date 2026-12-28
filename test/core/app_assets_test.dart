import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hayooo/core/assets/app_assets.dart';

void main() {
  test('all registered runtime assets and licenses exist on disk', () {
    expect(AppAssets.allRuntimeAssets.length, 72);
    for (final path in AppAssets.allRuntimeAssets) {
      expect(File(path).existsSync(), isTrue, reason: 'Missing asset: $path');
    }
    for (final license in AppAssets.allLicenses) {
      expect(
        File(license).existsSync(),
        isTrue,
        reason: 'Missing license: $license',
      );
    }
    expect(File('assets/images/phantom-blank.webp').existsSync(), isFalse);
    expect(File('assets/svg/brand/play-store-icon.svg').existsSync(), isFalse);
  });
}
