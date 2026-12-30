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
  CommonAssets get common => const _EmberCommonAssets();
  @override
  AuthAssets get auth => const _EmberAuthAssets();
  @override
  ProfileAssets get profile => const _EmberProfileAssets();
  @override
  SettingsAssets get settings => const _EmberSettingsAssets();
}

final class _EmberCommonAssets implements CommonAssets {
  const _EmberCommonAssets();
  @override
  AssetRef get logo => _asset(EmberFiles.common.logo.path);
  @override
  AssetRef get emptyState => _asset(EmberFiles.common.emptyState.path);
}

final class _EmberAuthAssets implements AuthAssets {
  const _EmberAuthAssets();
  @override
  AssetRef get welcomeIllustration => _asset(EmberFiles.auth.welcome.path);
  @override
  AssetRef get errorIllustration => _asset(EmberFiles.common.emptyState.path);
}

final class _EmberProfileAssets implements ProfileAssets {
  const _EmberProfileAssets();
  @override
  AssetRef get avatar => _asset(EmberFiles.profile.avatar.path);
  @override
  AssetRef get emptyActivity => _asset(EmberFiles.common.emptyState.path);
}

final class _EmberSettingsAssets implements SettingsAssets {
  const _EmberSettingsAssets();
  @override
  AssetRef get notificationsIllustration => _asset(EmberFiles.settings.notifications.path);
  @override
  AssetRef get savedIllustration => _asset(EmberFiles.settings.saved.path);
}
