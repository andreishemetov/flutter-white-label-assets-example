import 'package:flutter/widgets.dart';

import 'asset_ref.dart';

/// The application supplies the image; ui_kit owns no bundled artwork.
class AvatarWidget extends StatelessWidget {
  const AvatarWidget({
    required this.asset,
    this.size = 48,
    this.semanticLabel = 'Profile avatar',
    super.key,
  }) : assert(size > 0);

  final AssetRef asset;
  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: asset.svg(width: size, height: size, semanticLabel: semanticLabel),
  );
}
