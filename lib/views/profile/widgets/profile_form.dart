import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../profile_draft_provider.dart';

class ProfileForm extends ConsumerWidget {
  const ProfileForm({super.key, required this.draft});

  final ProfileDraft draft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    Widget detail(
      IconData icon,
      String label,
      String value, {
      ValueChanged<String>? onChanged,
      bool requireValue = false,
    }) {
      if (draft.isEditing && onChanged != null) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: TextFormField(
            key: ValueKey(label),
            initialValue: value,
            enabled: !draft.isSaving,
            textCapitalization: TextCapitalization.words,
            onChanged: onChanged,
            decoration: InputDecoration(
              labelText: label,
              prefixIcon: Icon(icon),
              errorText: requireValue && value.trim().isEmpty
                  ? 'Enter a wallet name'
                  : null,
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.onSurfaceVariant, size: 22),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    value.isEmpty ? 'Not set' : value,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            if (draft.isEditing)
              Icon(
                Icons.lock_outline_rounded,
                color: theme.colorScheme.onSurfaceVariant,
                size: 18,
              ),
          ],
        ),
      );
    }

    final controller = ref.read(profileDraftProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!draft.isEditing) const Divider(),
        detail(
          Icons.person_outline_rounded,
          'Full name',
          draft.name,
          onChanged: (v) => controller.state = ref
              .read(profileDraftProvider)
              .copyWith(name: v),
        ),
        if (draft.isGoogleAccount || draft.email.isNotEmpty) ...[
          if (!draft.isEditing) const Divider(indent: 40),
          detail(Icons.mail_outline_rounded, 'Email address', draft.email),
        ],
        if (draft.walletId != null) ...[
          if (!draft.isEditing) const Divider(indent: 40),
          detail(
            Icons.account_balance_wallet_outlined,
            'Wallet name',
            draft.walletName,
            requireValue: true,
            onChanged: (v) => controller.state = ref
                .read(profileDraftProvider)
                .copyWith(walletName: v),
          ),
        ],
        if (!draft.isEditing) const Divider(),
      ],
    );
  }
}
