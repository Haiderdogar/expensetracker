import 'package:flutter/material.dart';

import '../profile_draft_provider.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.draft});
  final ProfileDraft draft;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = draft.savedName.trim();
    final parts = name.split(RegExp(r'\s+'));
    final initials = name.isEmpty
        ? ''
        : (parts.first.characters.first +
                  (parts.length > 1 ? parts.last.characters.first : ''))
              .toUpperCase();
    return Column(
      children: [
        const SizedBox(height: 16),
        CircleAvatar(
          radius: 42,
          backgroundColor: theme.colorScheme.primaryContainer,
          foregroundColor: theme.colorScheme.primary,
          child: initials.isEmpty
              ? const Icon(Icons.person_outline_rounded, size: 40)
              : Padding(
                  padding: const EdgeInsets.all(10),
                  child: FittedBox(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: 16),
        Text(
          name.isEmpty ? 'Your profile' : name,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(fontSize: 25),
        ),
        const SizedBox(height: 6),
        Text(
          draft.isGoogleAccount ? 'Google account' : 'Local account',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
