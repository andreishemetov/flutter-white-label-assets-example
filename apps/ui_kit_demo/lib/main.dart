import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';

// These are application assets, so there is no package parameter.
const uiKitDemoAssets = UiKitAsstes(
  avatar: AssetRef(path: 'assets/avatar.svg'),
  logo: AssetRef(path: 'assets/logo.svg'),
  emptyState: AssetRef(path: 'assets/empty_state.svg'),
);

void main() => runApp(const UiKitDemoApp());

class UiKitDemoApp extends StatefulWidget {
  const UiKitDemoApp({super.key});

  @override
  State<UiKitDemoApp> createState() => _UiKitDemoAppState();
}

class _UiKitDemoAppState extends State<UiKitDemoApp> {
  bool _darkMode = false;

  ThemeData _theme(Brightness brightness) {
    final colors = ColorScheme.fromSeed(seedColor: const Color(0xFF6554A4), brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      cardTheme: CardThemeData(
        color: colors.surfaceContainerLow,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'UI Kit Demo',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
    home: _DemoPage(
      darkMode: _darkMode,
      onDarkModeChanged: (value) => setState(() => _darkMode = value),
    ),
  );
}

class _DemoPage extends StatelessWidget {
  const _DemoPage({required this.darkMode, required this.onDarkModeChanged});

  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          uiKitDemoAssets.logo.svg(width: 36, height: 36),
          const SizedBox(width: 12),
          const Text('UI Kit Demo'),
        ],
      ),
    ),
    body: SafeArea(
      child: ContentPage(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FeatureHeading(
              eyebrow: 'Standalone example',
              title: 'Your UI kit, on its own.',
              subtitle: 'Shared components with images supplied by this application.',
            ),
            const SizedBox(height: 24),
            SectionCard(
              child: Column(
                children: [
                  AvatarWidget(asset: uiKitDemoAssets.avatar, size: 108),
                  const SizedBox(height: 16),
                  Text('Jordan Quinn', style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  const Text(
                    'A small playground for reusable components.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    key: const ValueKey('show-asset-details'),
                    icon: const Icon(Icons.info_outline),
                    label: const Text('About this avatar'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Application-owned image'),
                        content: Text(
                          'The application supplies ${uiKitDemoAssets.avatar.path}. '
                          'The reusable widget has no brand dependency.',
                        ),
                        actions: [
                          TextButton(
                            key: const ValueKey('close-asset-details'),
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionCard(
              child: Column(
                children: [
                  uiKitDemoAssets.emptyState.svg(
                    height: 100,
                    semanticLabel: 'Empty collection illustration',
                  ),
                  const SizedBox(height: 12),
                  Text('A blank canvas', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  const Text(
                    'Build your own screens from the same UI kit.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    key: const ValueKey('demo-dark-mode'),
                    title: const Text('Dark appearance'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    value: darkMode,
                    onChanged: onDarkModeChanged,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
