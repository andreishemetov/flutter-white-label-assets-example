import 'package:app_shell/app_shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:ui_kit/ui_kit.dart';

import 'gen/assets.gen.dart';

AssetRef _asset(String path) => AssetRef(path: path, package: EmberFiles.package);

final class EmberAssets implements AppAssets {
  const EmberAssets();

  @override
  UiKitAsstes get common => UiKitAsstes(
    avatar: _asset(EmberFiles.profile.avatar.path),
    logo: _asset(EmberFiles.common.logo.path),
    emptyState: _asset(EmberFiles.common.emptyState.path),
  );

  @override
  AuthAssets get auth => AuthAssets(
    welcomeIllustration: _asset(EmberFiles.auth.welcome.path),
    errorIllustration: _asset(EmberFiles.common.emptyState.path),
  );

  @override
  ProfileAssets get profile =>
      ProfileAssets(emptyActivity: _asset(EmberFiles.common.emptyState.path));

  @override
  SettingsAssets get settings => SettingsAssets(
    notificationsIllustration: _asset(EmberFiles.settings.notifications.path),
    savedIllustration: _asset(EmberFiles.settings.saved.path),
  );
}
