import 'package:flutter/material.dart';

import '../../../widgets/app_surfaces.dart';
import '../../../widgets/expensee_brand.dart';

class LockSetupContent extends StatelessWidget {
  const LockSetupContent({super.key});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      height: 1.5,
    );
    Widget feature(IconData icon, String title, String description) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceIcon(icon),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(description, style: body),
              ],
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ExpenseeBrand(),
        const SizedBox(height: 54),
        Text(
          'Keep your finances private',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 34,
            height: 1.14,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'App lock protects your balances, transactions and notes on this device.',
          style: body?.copyWith(fontSize: 16),
        ),
        const SizedBox(height: 24),
        feature(
          Icons.dialpad_rounded,
          'Create a PIN',
          'Choose a four-digit code to open Expensee.',
        ),
        const Divider(indent: 58),
        feature(
          Icons.fingerprint_rounded,
          'Unlock with biometrics',
          'On supported devices, you can also use your fingerprint or face.',
        ),
      ],
    );
  }
}
