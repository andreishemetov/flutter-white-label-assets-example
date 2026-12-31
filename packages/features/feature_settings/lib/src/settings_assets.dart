import 'package:ui_kit/ui_kit.dart';

abstract interface class SettingsAssets {
  const factory SettingsAssets({
    required AssetRef notificationsIllustration,
    required AssetRef savedIllustration,
  }) = _SettingsAssets;

  AssetRef get notificationsIllustration;
  AssetRef get savedIllustration;
}

final class _SettingsAssets implements SettingsAssets {
  const _SettingsAssets({required this.notificationsIllustration, required this.savedIllustration});

  @override
  final AssetRef notificationsIllustration;
  @override
  final AssetRef savedIllustration;
}
