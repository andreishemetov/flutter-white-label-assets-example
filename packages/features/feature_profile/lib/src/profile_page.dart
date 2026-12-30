import 'package:demo_domain/demo_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ui_kit/ui_kit.dart';

import 'profile_assets.dart';
import 'profile_bloc.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({required this.repository, super.key});
  final AccountRepository repository;
  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProfileBloc(repository)..add(const ProfileRequested()),
    child: const _ProfileContent(),
  );
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent();
  @override
  Widget build(BuildContext context) {
    final assets = context.read<ProfileAssets>();
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) {
          if (state.loading) return const Center(child: CircularProgressIndicator());
          return Center(
            child: FilledButton(
              onPressed: () => context.read<ProfileBloc>().add(const ProfileRequested()),
              child: Text(state.error ?? 'Try again'),
            ),
          );
        }
        return ContentPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FeatureHeading(
                eyebrow: 'Your space',
                title: 'A profile that feels like you.',
                subtitle: 'The same screen and data. A different visual identity in each app.',
              ),
              const SizedBox(height: 24),
              SectionCard(
                child: Column(
                  children: [
                    assets.avatar.svg(width: 108, height: 108, semanticLabel: 'Profile avatar'),
                    const SizedBox(height: 14),
                    Text(
                      profile.name,
                      key: const ValueKey('profile-name'),
                      style: Theme.of(
                        context,
                      ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    Text(profile.email),
                    const SizedBox(height: 12),
                    Text(profile.bio, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.center,
                      children: [
                        Chip(
                          avatar: Icon(Icons.verified_outlined, size: 18),
                          label: Text('Verified demo account'),
                        ),
                        Chip(label: Text('Explorer plan')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      key: const ValueKey('profile-edit'),
                      onPressed: () async {
                        final bloc = context.read<ProfileBloc>();
                        final saved = await showModalBottomSheet<bool>(
                          context: context,
                          isScrollControlled: true,
                          useSafeArea: true,
                          builder: (_) => BlocProvider.value(
                            value: bloc,
                            child: _ProfileEditor(profile: profile),
                          ),
                        );
                        if (saved == true && context.mounted) {
                          ScaffoldMessenger.of(
                            context,
                          ).showSnackBar(const SnackBar(content: Text('Profile updated.')));
                        }
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit profile'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Recent activity',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Refresh activity',
                          onPressed: state.saving
                              ? null
                              : () => context.read<ProfileBloc>().add(const ProfileRequested()),
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                      ],
                    ),
                    if (profile.activity.isEmpty) ...[
                      assets.emptyActivity.svg(
                        height: 110,
                        semanticLabel: 'Empty activity illustration',
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'A fresh start',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Edit your profile to add your first activity.',
                        textAlign: TextAlign.center,
                      ),
                    ] else
                      for (final item in profile.activity)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.check_circle_outline_rounded),
                          title: Text(item),
                          subtitle: const Text('Just now · stored in memory'),
                        ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileEditor extends StatefulWidget {
  const _ProfileEditor({required this.profile});
  final DemoProfile profile;
  @override
  State<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<_ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _bio = TextEditingController(text: widget.profile.bio);
  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocConsumer<ProfileBloc, ProfileState>(
    listenWhen: (previous, current) => previous.revision != current.revision,
    listener: (context, _) => Navigator.of(context).pop(true),
    builder: (context, state) => Padding(
      padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Edit your profile', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 20),
                TextFormField(
                  key: const ValueKey('profile-edit-name'),
                  controller: _name,
                  maxLength: 40,
                  enabled: !state.saving,
                  decoration: const InputDecoration(labelText: 'Display name'),
                  validator: (value) =>
                      value == null || value.trim().isEmpty ? 'Enter a display name.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('profile-edit-bio'),
                  controller: _bio,
                  maxLength: 160,
                  maxLines: 3,
                  enabled: !state.saving,
                  decoration: const InputDecoration(labelText: 'A little about you'),
                ),
                if (state.error != null)
                  Text(state.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                const SizedBox(height: 12),
                FilledButton(
                  key: const ValueKey('profile-save'),
                  onPressed: state.saving
                      ? null
                      : () {
                          if (_form.currentState!.validate()) {
                            context.read<ProfileBloc>().add(
                              ProfileSaved(name: _name.text, bio: _bio.text),
                            );
                          }
                        },
                  child: Text(state.saving ? 'Saving…' : 'Save profile'),
                ),
                TextButton(
                  onPressed: state.saving ? null : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
