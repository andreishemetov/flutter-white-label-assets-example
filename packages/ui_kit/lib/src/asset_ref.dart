import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A file reference that keeps the physical package owner attached.
final class AssetRef {
  const AssetRef({required this.path, required this.package});

  final String path;
  final String package;
  String get keyName => 'packages/$package/$path';

  Widget svg({double? width, double? height, BoxFit fit = BoxFit.contain, String? semanticLabel}) =>
      SvgPicture.asset(
        path,
        package: package,
        width: width,
        height: height,
        fit: fit,
        semanticsLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      );

  Image image({double? width, double? height, BoxFit fit = BoxFit.contain}) =>
      Image.asset(path, package: package, width: width, height: height, fit: fit);
}
