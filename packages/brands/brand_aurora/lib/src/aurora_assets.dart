import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:ui_kit/ui_kit.dart';

import 'gen/assets.gen.dart';

AssetRef _asset(String path) => AssetRef(path: path, package: AuroraFiles.package);

final class AuroraAssets {
  const AuroraAssets();

  UiKitAsstes get common => UiKitAsstes(
    logo: _asset(AuroraFiles.common.logo.path),
    emptyState: _asset(AuroraFiles.common.emptyState.path),
    avatar: _asset(AuroraFiles.profile.avatar.path),
  );

  AuthAssets get auth => AuthAssets(
    welcomeIllustration: _asset(AuroraFiles.auth.welcome.path),
    errorIllustration: _asset(AuroraFiles.common.emptyState.path),
  );

  ProfileAssets get profile =>
      ProfileAssets(emptyActivity: _asset(AuroraFiles.common.emptyState.path));

  SettingsAssets get settings => SettingsAssets(
    notificationsIllustration: _asset(AuroraFiles.settings.notifications.path),
    savedIllustration: _asset(AuroraFiles.settings.saved.path),
  );
}
