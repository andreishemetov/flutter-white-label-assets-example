import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:ui_kit/ui_kit.dart';

/// Application composition, not a feature-to-feature dependency.
abstract interface class AppAssets {
  CommonAssets get common;
  AuthAssets get auth;
  ProfileAssets get profile;
  SettingsAssets get settings;
}

extension AppAssetsInventory on AppAssets {
  List<AssetRef> get all => [
    common.logo,
    common.emptyState,
    auth.welcomeIllustration,
    auth.errorIllustration,
    profile.avatar,
    profile.emptyActivity,
    settings.notificationsIllustration,
    settings.savedIllustration,
  ];
}
