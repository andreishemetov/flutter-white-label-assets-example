import 'package:demo_domain/demo_domain.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:ui_kit/ui_kit.dart';

// The host supplies all references, without a brand or implicit fallback.
const _welcomeImage = AssetRef(path: 'assets/welcome.svg');
const _errorImage = AssetRef(path: 'assets/error.svg');

const authDemoAssets = AuthAssets(
  welcomeIllustration: _welcomeImage,
  errorIllustration: _errorImage,
);

// Reuse existing files for the demo's logo/empty-state roles; no copies are needed.
const authDemoUiKitAssets = UiKitAsstes(
  avatar: AssetRef(path: 'assets/avatar.svg'),
  logo: _welcomeImage,
  emptyState: _errorImage,
);

void main() => runApp(const AuthDemoApp());

class AuthDemoApp extends StatefulWidget {
  const AuthDemoApp({this.repository, super.key});
  final AccountRepository? repository;

  @override
  State<AuthDemoApp> createState() => _AuthDemoAppState();
}

class _AuthDemoAppState extends State<AuthDemoApp> {
  late final _repository = widget.repository ?? MockAccountRepository();
  DemoProfile? _profile;
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    await _repository.signOut();
    if (!mounted) return;
    setState(() {
      _profile = null;
      _signingOut = false;
    });
  }

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      Provider<AuthAssets>.value(value: authDemoAssets),
      Provider<UiKitAsstes>.value(value: authDemoUiKitAssets),
    ],
    child: MaterialApp(
      title: 'Auth Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3868A6)),
        cardTheme: CardThemeData(
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(minimumSize: const Size(44, 48)),
        ),
      ),
      home: Scaffold(
        appBar: AppBar(title: const Text('Auth Demo')),
        body: SafeArea(
          child: _profile == null
              ? AuthPage(
                  repository: _repository,
                  description: 'Try the mocked sign-in flow without a brand package.',
                  onSignedIn: (profile) => setState(() => _profile = profile),
                )
              : _SignedInPage(profile: _profile!, signingOut: _signingOut, onSignOut: _signOut),
        ),
      ),
    ),
  );
}

class _SignedInPage extends StatelessWidget {
  const _SignedInPage({required this.profile, required this.signingOut, required this.onSignOut});
  final DemoProfile profile;
  final bool signingOut;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) => ContentPage(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const FeatureHeading(
          eyebrow: 'Authentication complete',
          title: "You're signed in.",
          subtitle: 'This is the end of the standalone authentication demo.',
        ),
        const SizedBox(height: 24),
        SectionCard(
          child: Column(
            children: [
              AvatarWidget(
                key: const ValueKey('auth-demo-avatar'),
                asset: context.read<UiKitAsstes>().avatar,
                size: 108,
              ),
              const SizedBox(height: 16),
              Text(
                profile.name,
                key: const ValueKey('auth-demo-user'),
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(profile.email),
              const SizedBox(height: 20),
              const Text(
                'The host handles the signed-in result. No profile or settings feature is loaded.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                key: const ValueKey('auth-demo-sign-out'),
                onPressed: signingOut ? null : onSignOut,
                icon: const Icon(Icons.logout_rounded),
                label: Text(signingOut ? 'Signing out…' : 'Sign out'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
