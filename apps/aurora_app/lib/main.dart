import 'package:app_shell/app_shell.dart';
import 'package:brand_aurora/brand_aurora.dart';
import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';

void main() => runApp(const AuroraApp());

class AuroraApp extends StatelessWidget {
  const AuroraApp({this.repository, super.key});
  final AccountRepository? repository;
  @override
  Widget build(BuildContext context) => DemoApp(
    name: 'Aurora',
    tagline: 'A little more possibility.',
    seedColor: const Color(0xFF167D8D),
    assets: const AuroraAssets(),
    repository: repository,
  );
}
