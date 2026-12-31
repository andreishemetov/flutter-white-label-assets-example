import 'package:ui_kit/ui_kit.dart';

abstract interface class ProfileAssets {
  const factory ProfileAssets({required AssetRef emptyActivity}) = _ProfileAssets;

  AssetRef get emptyActivity;
}

final class _ProfileAssets implements ProfileAssets {
  const _ProfileAssets({required this.emptyActivity});

  @override
  final AssetRef emptyActivity;
}
