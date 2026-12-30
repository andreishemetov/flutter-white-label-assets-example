import 'package:app_shell/app_shell.dart';
import 'package:brand_ember/brand_ember.dart';
import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';

void main() => runApp(const EmberApp());

class EmberApp extends StatelessWidget {
  const EmberApp({this.repository, super.key});
  final AccountRepository? repository;
  @override
  Widget build(BuildContext context) => DemoApp(
    name: 'Ember',
    tagline: 'A warmer way to connect.',
    seedColor: const Color(0xFFAE4B35),
    assets: const EmberAssets(),
    repository: repository,
  );
}
