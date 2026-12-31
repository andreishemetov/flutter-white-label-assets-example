import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

class _AvatarBundle extends CachingAssetBundle {
  final loadedKeys = <String>[];

  @override
  Future<ByteData> load(String key) async {
    loadedKeys.add(key);
    if (key != 'packages/brand_example/assets/avatar.svg') {
      throw StateError('Unexpected asset requested: $key');
    }
    final bytes = Uint8List.fromList(
      utf8.encode(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 48 48">'
        '<circle cx="24" cy="24" r="24" fill="#66748E"/></svg>',
      ),
    );
    return ByteData.sublistView(bytes);
  }
}

void main() {
  testWidgets('AvatarWidget loads the explicitly supplied package reference', (tester) async {
    const asset = AssetRef(path: 'assets/avatar.svg', package: 'brand_example');
    final bundle = _AvatarBundle();
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: bundle,
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: AvatarWidget(asset: asset),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(bundle.loadedKeys, contains(asset.keyName));
    expect(tester.widget<AvatarWidget>(find.byType(AvatarWidget)).asset, same(asset));
    expect(tester.widget<SvgPicture>(find.byType(SvgPicture)).width, 48);
    expect(tester.takeException(), isNull);
  });
}
