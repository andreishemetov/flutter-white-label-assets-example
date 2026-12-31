import 'package:aurora_app/main.dart';
import 'package:brand_aurora/brand_aurora.dart';
import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Brand assets exist and the other brand is absent', (tester) async {
    const assets = AuroraAssets();
    final references = <AssetRef>[
      assets.common.logo,
      assets.common.emptyState,
      assets.auth.welcomeIllustration,
      assets.auth.errorIllustration,
      assets.common.avatar,
      assets.profile.emptyActivity,
      assets.settings.notificationsIllustration,
      assets.settings.savedIllustration,
    ];
    final keys = references.map((asset) => asset.keyName).toSet();
    expect(references.length, 8);
    expect(keys.length, 6);
    expect(assets.common.avatar.package, 'brand_aurora');
    expect(assets.auth.errorIllustration.keyName, assets.common.emptyState.keyName);
    expect(assets.profile.emptyActivity.keyName, assets.common.emptyState.keyName);
    for (final key in keys) {
      expect((await rootBundle.load(key)).lengthInBytes, greaterThan(0));
    }
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(manifest.listAssets().where((key) => key.contains('brand_ember')), isEmpty);
  });

  testWidgets('Sign in, edit profile, save settings, and sign out', (tester) async {
    tester.view.physicalSize = const Size(1100, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AuroraApp(repository: MockAccountRepository(latency: Duration.zero)));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('auth-email')), 'wrong@example.com');
    await tester.enterText(find.byKey(const Key('auth-password')), 'wrongpass');
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-error')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('auth-fill-demo')));
    await tester.tap(find.byKey(const Key('auth-fill-demo')));
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Avery Lane'), findsWidgets);
    await tester.tap(find.byKey(const Key('profile-edit')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile-edit-name')), 'Avery Taylor');
    await tester.tap(find.byKey(const Key('profile-save')));
    await tester.pumpAndSettle();
    expect(find.text('Avery Taylor'), findsWidgets);
    await tester.tap(find.byKey(const Key('nav-settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings-dark-mode')));
    await tester.ensureVisible(find.byKey(const Key('settings-save')));
    await tester.tap(find.byKey(const Key('settings-save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('settings-saved')), findsOneWidget);
    expect(find.byType(AvatarWidget), findsOneWidget);
    final avatar = tester.widget<AvatarWidget>(find.byType(AvatarWidget));
    expect(avatar.asset.package, 'brand_aurora');
    final context = tester.element(find.byKey(const Key('settings-save')));
    expect(Theme.of(context).brightness, Brightness.dark);
    await tester.ensureVisible(find.byKey(const Key('settings-sign-out')));
    await tester.tap(find.byKey(const Key('settings-sign-out')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-sign-out')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
  });

  testWidgets('Sign-in screen fits a small phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AuroraApp(repository: MockAccountRepository(latency: Duration.zero)));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('auth-fill-demo')));
    expect(find.byKey(const Key('auth-fill-demo')), findsOneWidget);
  });
}
