import 'package:demo_domain/demo_domain.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_profile/feature_profile.dart';
import 'package:feature_settings/feature_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'app_assets.dart';
import 'app_assets_scope.dart';
import 'session_bloc.dart';

class DemoApp extends StatefulWidget {
  const DemoApp({
    required this.name,
    required this.tagline,
    required this.seedColor,
    required this.assets,
    this.repository,
    super.key,
  });
  final String name;
  final String tagline;
  final Color seedColor;
  final AppAssets assets;
  final AccountRepository? repository;
  @override
  State<DemoApp> createState() => _DemoAppState();
}

class _DemoAppState extends State<DemoApp> {
  late final _repository = widget.repository ?? MockAccountRepository();
  late final _session = SessionBloc(_repository);
  @override
  void dispose() {
    _session.close();
    super.dispose();
  }

  ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(seedColor: widget.seedColor, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarTheme(backgroundColor: colors.surface, scrolledUnderElevation: 0),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colors.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colors.outlineVariant.withValues(alpha: .5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(44, 50),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: const Size(44, 48)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: colors.surfaceContainerLow),
    );
  }

  @override
  Widget build(BuildContext context) => AppAssetsScope(
    assets: widget.assets,
    child: BlocBuilder<SessionBloc, SessionState>(
      bloc: _session,
      builder: (context, session) => MaterialApp(
        title: widget.name,
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: session.darkMode ? ThemeMode.dark : ThemeMode.light,
        home: session.profile == null
            ? _AppFrame(
                name: widget.name,
                tagline: widget.tagline,
                child: AuthPage(
                  repository: _repository,
                  onSignedIn: (profile) => _session.add(SessionStarted(profile)),
                ),
              )
            : _MemberHome(
                name: widget.name,
                tagline: widget.tagline,
                repository: _repository,
                onSignOut: () => _session.add(const SessionEnded()),
                onAppearanceChanged: (dark) => _session.add(AppearanceChanged(dark)),
              ),
      ),
    ),
  );
}

class _AppFrame extends StatelessWidget {
  const _AppFrame({
    required this.name,
    required this.tagline,
    required this.child,
    this.navigation,
  });
  final String name;
  final String tagline;
  final Widget child;
  final Widget? navigation;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 82,
      titleSpacing: 24,
      title: Row(
        children: [
          context.read<CommonAssets>().logo.svg(width: 38, height: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: -.5)),
                Text(tagline, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Chip(label: Text('ASSET DEMO', style: TextStyle(fontSize: 10, letterSpacing: 1))),
        ],
      ),
    ),
    body: SafeArea(top: false, child: child),
    bottomNavigationBar: navigation,
  );
}

class _MemberHome extends StatefulWidget {
  const _MemberHome({
    required this.name,
    required this.tagline,
    required this.repository,
    required this.onSignOut,
    required this.onAppearanceChanged,
  });
  final String name;
  final String tagline;
  final AccountRepository repository;
  final VoidCallback onSignOut;
  final ValueChanged<bool> onAppearanceChanged;
  @override
  State<_MemberHome> createState() => _MemberHomeState();
}

class _MemberHomeState extends State<_MemberHome> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => _AppFrame(
    name: widget.name,
    tagline: widget.tagline,
    navigation: NavigationBar(
      selectedIndex: _index,
      onDestinationSelected: (index) => setState(() => _index = index),
      destinations: const [
        NavigationDestination(
          key: ValueKey('nav-profile'),
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
        NavigationDestination(
          key: ValueKey('nav-settings'),
          icon: Icon(Icons.tune_rounded),
          label: 'Settings',
        ),
      ],
    ),
    child: IndexedStack(
      index: _index,
      children: [
        ProfilePage(repository: widget.repository),
        SettingsPage(
          repository: widget.repository,
          onSignOut: widget.onSignOut,
          onAppearanceChanged: widget.onAppearanceChanged,
        ),
      ],
    ),
  );
}
