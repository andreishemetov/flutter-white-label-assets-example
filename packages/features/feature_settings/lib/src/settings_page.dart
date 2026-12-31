import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'settings_assets.dart';
import 'settings_bloc.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    required this.repository,
    required this.onSignOut,
    required this.onAppearanceChanged,
    super.key,
  });
  final AccountRepository repository;
  final VoidCallback onSignOut;
  final ValueChanged<bool> onAppearanceChanged;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SettingsBloc(repository)..add(const SettingsRequested()),
    child: _SettingsContent(onSignOut: onSignOut, onAppearanceChanged: onAppearanceChanged),
  );
}

class _SettingsContent extends StatelessWidget {
  const _SettingsContent({required this.onSignOut, required this.onAppearanceChanged});
  final VoidCallback onSignOut;
  final ValueChanged<bool> onAppearanceChanged;
  @override
  Widget build(BuildContext context) {
    final assets = context.read<SettingsAssets>();
    return BlocConsumer<SettingsBloc, SettingsState>(
      listenWhen: (previous, current) => previous.revision != current.revision,
      listener: (context, state) {
        onAppearanceChanged(state.preferences.darkMode);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Preferences saved.')));
      },
      builder: (context, state) {
        if (state.loading) return const Center(child: CircularProgressIndicator());
        final prefs = state.preferences;
        void change(DemoPreferences value) =>
            context.read<SettingsBloc>().add(SettingsChanged(value));
        return ContentPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FeatureHeading(
                eyebrow: 'Make it yours',
                title: 'Small choices. Better days.',
                subtitle: 'Preferences are mocked, editable, and shared across your session.',
              ),
              const SizedBox(height: 24),
              SectionCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        AvatarWidget(asset: context.read<UiKitAsstes>().avatar, size: 36),
                        const SizedBox(width: 12),
                        const Expanded(child: Text('Your account preferences')),
                      ],
                    ),
                    const SizedBox(height: 12),
                    assets.notificationsIllustration.svg(
                      height: 120,
                      semanticLabel: 'Preferences illustration',
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      key: const ValueKey('settings-notifications'),
                      title: const Text('Push notifications'),
                      subtitle: const Text('A helpful nudge, when you need one.'),
                      secondary: const Icon(Icons.notifications_none_rounded),
                      value: prefs.notifications,
                      onChanged: state.saving
                          ? null
                          : (value) => change(prefs.copyWith(notifications: value)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const ValueKey('settings-digest'),
                      title: const Text('Weekly digest'),
                      subtitle: const Text('One quiet summary at the end of the week.'),
                      secondary: const Icon(Icons.mark_email_unread_outlined),
                      value: prefs.weeklyDigest,
                      onChanged: state.saving
                          ? null
                          : (value) => change(prefs.copyWith(weeklyDigest: value)),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      key: const ValueKey('settings-dark-mode'),
                      title: const Text('Dark appearance'),
                      subtitle: const Text('Applied when you save your preferences.'),
                      secondary: const Icon(Icons.dark_mode_outlined),
                      value: prefs.darkMode,
                      onChanged: state.saving
                          ? null
                          : (value) => change(prefs.copyWith(darkMode: value)),
                    ),
                    if (state.error != null)
                      Padding(padding: const EdgeInsets.all(12), child: Text(state.error!)),
                    if (state.saved)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            assets.savedIllustration.svg(width: 40, height: 40),
                            const SizedBox(width: 10),
                            const Text(
                              'All set. Your preferences are saved.',
                              key: ValueKey('settings-saved'),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('settings-save'),
                        onPressed: state.saving
                            ? null
                            : () => context.read<SettingsBloc>().add(const SettingsSaved()),
                        child: Text(state.saving ? 'Saving…' : 'Save preferences'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                key: const ValueKey('settings-sign-out'),
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Sign out'),
                onPressed: state.saving
                    ? null
                    : () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Leave for now?'),
                            content: const Text(
                              'Your edits stay in this demo until the app restarts.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Stay'),
                              ),
                              FilledButton(
                                key: const ValueKey('confirm-sign-out'),
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Sign out'),
                              ),
                            ],
                          ),
                        );
                        if (confirmed == true) onSignOut();
                      },
              ),
            ],
          ),
        );
      },
    );
  }
}
