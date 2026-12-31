import 'package:auth_demo/main.dart';
import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Only the host authentication illustrations are bundled', (tester) async {
    final keys = {
      authDemoAssets.welcomeIllustration.keyName,
      authDemoAssets.errorIllustration.keyName,
      authDemoUiKitAssets.avatar.keyName,
    };
    expect(keys, {'assets/welcome.svg', 'assets/error.svg', 'assets/avatar.svg'});
    expect(authDemoUiKitAssets.avatar.package, isNull);
    expect(authDemoUiKitAssets.logo.keyName, authDemoAssets.welcomeIllustration.keyName);
    expect(authDemoUiKitAssets.emptyState.keyName, authDemoAssets.errorIllustration.keyName);
    expect(authDemoAssets.welcomeIllustration.package, isNull);
    for (final key in keys) {
      expect((await rootBundle.load(key)).lengthInBytes, greaterThan(0));
    }
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    expect(manifest.listAssets().where((key) => key.endsWith('.svg')).toSet(), keys);
  });

  testWidgets('Invalid credentials, successful sign-in, and sign-out work without brands', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1100, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AuthDemoApp(repository: MockAccountRepository(latency: Duration.zero)));
    await tester.pumpAndSettle();
    expect(find.text('Try the mocked sign-in flow without a brand package.'), findsOneWidget);
    expect(find.textContaining('explore all three flows'), findsNothing);
    await tester.enterText(find.byKey(const Key('auth-email')), 'wrong@example.com');
    await tester.enterText(find.byKey(const Key('auth-password')), 'wrongpass');
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-error')), findsOneWidget);
    await tester.tap(find.byKey(const Key('auth-fill-demo')));
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-demo-user')), findsOneWidget);
    expect(find.text('Avery Lane'), findsOneWidget);
    final avatarContext = tester.element(find.byKey(const Key('auth-demo-avatar')));
    expect(avatarContext.read<UiKitAsstes>(), same(authDemoUiKitAssets));

    expect(
      tester.widget<AvatarWidget>(find.byKey(const Key('auth-demo-avatar'))).asset,
      same(authDemoUiKitAssets.avatar),
    );
    expect(find.byKey(const Key('auth-submit')), findsNothing);
    await tester.tap(find.byKey(const Key('auth-demo-sign-out')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-submit')), findsOneWidget);
    expect(find.byKey(const Key('auth-demo-user')), findsNothing);
  });

  testWidgets('Standalone sign-in flow works on a small phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(AuthDemoApp(repository: MockAccountRepository(latency: Duration.zero)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('auth-fill-demo')));
    await tester.tap(find.byKey(const Key('auth-fill-demo')));
    await tester.ensureVisible(find.byKey(const Key('auth-submit')));
    await tester.tap(find.byKey(const Key('auth-submit')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('auth-demo-user')), findsOneWidget);
    expect(find.byKey(const Key('auth-demo-avatar')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
