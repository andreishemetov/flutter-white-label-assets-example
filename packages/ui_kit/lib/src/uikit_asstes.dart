import 'asset_ref.dart';

abstract interface class UiKitAsstes {
  const factory UiKitAsstes({
    required AssetRef avatar,
    required AssetRef logo,
    required AssetRef emptyState,
  }) = _UiKitAsstes;

  AssetRef get avatar;
  AssetRef get logo;
  AssetRef get emptyState;
}

final class _UiKitAsstes implements UiKitAsstes {
  const _UiKitAsstes({required this.avatar, required this.logo, required this.emptyState});

  @override
  final AssetRef avatar;
  @override
  final AssetRef logo;
  @override
  final AssetRef emptyState;
}
