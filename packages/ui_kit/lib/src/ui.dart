import 'package:flutter/material.dart';

const pagePadding = EdgeInsets.all(24);

class ContentPage extends StatelessWidget {
  const ContentPage({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: pagePadding,
    child: Center(
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: child),
    ),
  );
}

class SectionCard extends StatelessWidget {
  const SectionCard({required this.child, super.key});
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    margin: EdgeInsets.zero,
    child: Padding(padding: const EdgeInsets.all(24), child: child),
  );
}

class FeatureHeading extends StatelessWidget {
  const FeatureHeading({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    super.key,
  });
  final String eyebrow;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow.toUpperCase(),
        style: TextStyle(
          letterSpacing: 2,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        title,
        style: Theme.of(
          context,
        ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -1),
      ),
      const SizedBox(height: 8),
      Text(
        subtitle,
        style: Theme.of(
          context,
        ).textTheme.bodyLarge?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}
