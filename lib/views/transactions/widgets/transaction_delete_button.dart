import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/error_handler.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../transactions_ui_providers.dart';

class TransactionDeleteButton extends ConsumerWidget {
  const TransactionDeleteButton({super.key, required this.transaction});

  final TransactionModel transaction;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaving = ref.watch(transactionFormProvider(transaction)).isSaving;
    return IconButton(
      tooltip: 'Delete transaction',
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: isSaving ? null : () => _delete(context, ref),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete transaction?',
      message:
          'This transaction will be removed from your history. This action cannot be undone.',
    );
    if (confirmed != true || !context.mounted) return;
    final draft = ref.read(transactionFormProvider(transaction));
    ref.read(transactionFormProvider(transaction).notifier).state = draft
        .copyWith(isSaving: true);
    try {
      await ref.read(transactionsProvider.notifier).delete(transaction.id);
      if (context.mounted) Navigator.of(context).pop('deleted');
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(ErrorHandler.message(error))));
      }
    } finally {
      if (context.mounted) {
        ref.read(transactionFormProvider(transaction).notifier).state = draft
            .copyWith(isSaving: false);
      }
    }
  }
}
