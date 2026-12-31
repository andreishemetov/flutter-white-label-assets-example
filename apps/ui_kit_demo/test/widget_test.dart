import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:ui_kit_demo/main.dart';

void main() {
  testWidgets('Only application images are bundled', (tester) async {
    final keys = {
      uiKitDemoAssets.avatar.keyName,
      uiKitDemoAssets.logo.keyName,
      uiKitDemoAssets.emptyState.keyName,
    };
    expect(keys.length, 3);
    expect(uiKitDemoAssets.avatar.package, isNull);
    expect(uiKitDemoAssets.avatar.keyName, 'assets/avatar.svg');
    for (final key in keys) {
      expect((await rootBundle.load(key)).lengthInBytes, greaterThan(0));
    }
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final svgs = manifest.listAssets().where((key) => key.endsWith('.svg')).toSet();
    expect(svgs, keys);
    expect(svgs.where((key) => key.startsWith('packages/')), isEmpty);
  });

  testWidgets('Shared widgets work with local assets, dialog and theme switching', (tester) async {
    tester.view.physicalSize = const Size(1100, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const UiKitDemoApp());
    await tester.pumpAndSettle();
    expect(find.text('Jordan Quinn'), findsOneWidget);
    expect(
      tester.widget<AvatarWidget>(find.byType(AvatarWidget)).asset,
      same(uiKitDemoAssets.avatar),
    );
    await tester.tap(find.byKey(const Key('show-asset-details')));
    await tester.pumpAndSettle();
    expect(find.text('Application-owned image'), findsOneWidget);
    await tester.tap(find.byKey(const Key('close-asset-details')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('demo-dark-mode')));
    await tester.tap(find.byKey(const Key('demo-dark-mode')));
    await tester.pumpAndSettle();
    final context = tester.element(find.byKey(const Key('demo-dark-mode')));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Standalone demo fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const UiKitDemoApp());
    await tester.pumpAndSettle();
    expect(find.byType(AvatarWidget), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('demo-dark-mode')));
    expect(tester.takeException(), isNull);
  });
}
