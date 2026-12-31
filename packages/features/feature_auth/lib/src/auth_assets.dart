import 'package:ui_kit/ui_kit.dart';

abstract interface class AuthAssets {
  const factory AuthAssets({
    required AssetRef welcomeIllustration,
    required AssetRef errorIllustration,
  }) = _AuthAssets;

  AssetRef get welcomeIllustration;
  AssetRef get errorIllustration;
}

final class _AuthAssets implements AuthAssets {
  const _AuthAssets({required this.welcomeIllustration, required this.errorIllustration});

  @override
  final AssetRef welcomeIllustration;
  @override
  final AssetRef errorIllustration;
}
