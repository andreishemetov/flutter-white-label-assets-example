import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'auth_assets.dart';
import 'auth_bloc.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({
    required this.repository,
    required this.onSignedIn,
    this.description = 'Use the fictional demo account to explore all three flows.',
    super.key,
  });
  final AccountRepository repository;
  final ValueChanged<DemoProfile> onSignedIn;
  final String description;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AuthBloc(repository),
    child: _SignInForm(onSignedIn: onSignedIn, description: description),
  );
}

class _SignInForm extends StatefulWidget {
  const _SignInForm({required this.onSignedIn, required this.description});
  final ValueChanged<DemoProfile> onSignedIn;
  final String description;
  @override
  State<_SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<_SignInForm> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_form.currentState!.validate()) {
      context.read<AuthBloc>().add(AuthSubmitted(email: _email.text, password: _password.text));
    }
  }

  @override
  Widget build(BuildContext context) {
    final assets = context.read<AuthAssets>();
    final colors = Theme.of(context).colorScheme;
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (_, state) {
        if (state.profile != null) widget.onSignedIn(state.profile!);
      },
      builder: (context, state) {
        final busy = state.status == AuthStatus.submitting;
        return ContentPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const FeatureHeading(
                eyebrow: 'A familiar flow. A different identity.',
                title: 'Welcome to your next chapter.',
                subtitle: 'One shared feature package. Artwork chosen by your application.',
              ),
              const SizedBox(height: 24),
              SectionCard(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final illustration = Column(
                      children: [
                        assets.welcomeIllustration.svg(
                          height: 190,
                          semanticLabel: 'Welcome illustration',
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'A little space for what matters.',
                          style: Theme.of(context).textTheme.titleMedium,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Your profile and preferences, together.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    );
                    final form = Form(
                      key: _form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Sign in',
                            style: Theme.of(
                              context,
                            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          Text(widget.description),
                          const SizedBox(height: 20),
                          TextFormField(
                            key: const ValueKey('auth-email'),
                            controller: _email,
                            enabled: !busy,
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.alternate_email_rounded),
                            ),
                            validator: (value) => value != null && value.contains('@')
                                ? null
                                : 'Enter an email address.',
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            key: const ValueKey('auth-password'),
                            controller: _password,
                            enabled: !busy,
                            obscureText: _obscure,
                            onFieldSubmitted: (_) {
                              if (!busy) _submit();
                            },
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              suffixIcon: IconButton(
                                tooltip: _obscure ? 'Show password' : 'Hide password',
                                onPressed: () => setState(() => _obscure = !_obscure),
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                            validator: (value) => value != null && value.length >= 6
                                ? null
                                : 'Use at least 6 characters.',
                          ),
                          if (state.error != null) ...[
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                assets.errorIllustration.svg(width: 48, height: 48),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    state.error!,
                                    key: const ValueKey('auth-error'),
                                    style: TextStyle(color: colors.error),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const ValueKey('auth-submit'),
                            onPressed: busy ? null : _submit,
                            child: busy
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Text('Continue'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton(
                            key: const ValueKey('auth-fill-demo'),
                            onPressed: busy
                                ? null
                                : () {
                                    _email.text = MockAccountRepository.email;
                                    _password.text = MockAccountRepository.password;
                                  },
                            child: const Text('Fill demo account'),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'avery@example.com  /  demo1234',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    );
                    if (constraints.maxWidth < 580) {
                      return Column(children: [illustration, const SizedBox(height: 28), form]);
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: illustration),
                        const SizedBox(width: 36),
                        Expanded(child: form),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Demo only · Mocked data · No backend connection',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      },
    );
  }
}
