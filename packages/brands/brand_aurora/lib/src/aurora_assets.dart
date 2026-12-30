import 'package:app_shell/app_shell.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:ui_kit/ui_kit.dart';

import 'gen/assets.gen.dart';

AssetRef _asset(String path) => AssetRef(path: path, package: AuroraFiles.package);

final class AuroraAssets implements AppAssets {
  const AuroraAssets();
  @override
  CommonAssets get common => const _AuroraCommonAssets();
  @override
  AuthAssets get auth => const _AuroraAuthAssets();
  @override
  ProfileAssets get profile => const _AuroraProfileAssets();
  @override
  SettingsAssets get settings => const _AuroraSettingsAssets();
}

final class _AuroraCommonAssets implements CommonAssets {
  const _AuroraCommonAssets();
  @override
  AssetRef get logo => _asset(AuroraFiles.common.logo.path);
  @override
  AssetRef get emptyState => _asset(AuroraFiles.common.emptyState.path);
}

final class _AuroraAuthAssets implements AuthAssets {
  const _AuroraAuthAssets();
  @override
  AssetRef get welcomeIllustration => _asset(AuroraFiles.auth.welcome.path);
  @override
  AssetRef get errorIllustration => _asset(AuroraFiles.common.emptyState.path);
}

final class _AuroraProfileAssets implements ProfileAssets {
  const _AuroraProfileAssets();
  @override
  AssetRef get avatar => _asset(AuroraFiles.profile.avatar.path);
  @override
  AssetRef get emptyActivity => _asset(AuroraFiles.common.emptyState.path);
}

final class _AuroraSettingsAssets implements SettingsAssets {
  const _AuroraSettingsAssets();
  @override
  AssetRef get notificationsIllustration => _asset(AuroraFiles.settings.notifications.path);
  @override
  AssetRef get savedIllustration => _asset(AuroraFiles.settings.saved.path);
}
