import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A bundle reference: package-owned when supplied, application-local otherwise.
final class AssetRef {
  const AssetRef({required this.path, this.package});

  final String path;

  /// Null refers to the host application's asset bundle.
  final String? package;
  String get keyName => package == null ? path : 'packages/$package/$path';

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
