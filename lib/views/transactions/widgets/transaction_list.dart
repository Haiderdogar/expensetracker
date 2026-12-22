import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/app_snackbars.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/transaction_provider.dart';
import '../../../widgets/shimmer_loader.dart';
import '../transactions_ui_providers.dart';
import 'transaction_tile.dart';

class TransactionList extends ConsumerWidget {
  const TransactionList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final search = ref.watch(transactionSearchProvider);
    final categories = ref.watch(selectedCategoryFiltersProvider);
    final transactionsAsync = ref.watch(transactionsProvider);

    if (transactionsAsync.isLoading && !transactionsAsync.hasValue) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: ShimmerList(),
      );
    }

    if (transactionsAsync.hasError && !transactionsAsync.hasValue) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.expenseRed,
              ),
              const SizedBox(height: 12),
              Text(
                'Something went wrong',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                transactionsAsync.error.toString(),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      );
    }

    final all = transactionsAsync.value ?? [];
    final hasCategoryFilter = categories != null && categories.isNotEmpty;
    final query = search.trim().toLowerCase();

    // ── Local realtime search & filtering (in-memory, instant, zero latency) ──
    final filtered = all.where((t) {
      if (hasCategoryFilter && !categories.contains(t.categoryId)) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchesTitle = t.title.toLowerCase().contains(query);
        final matchesNote = t.note?.toLowerCase().contains(query) ?? false;
        if (!matchesTitle && !matchesNote) return false;
      }
      return true;
    }).toList();

    if (filtered.isEmpty) {
      return _EmptyState(
        hasFilter: search.isNotEmpty || hasCategoryFilter,
        onResetFilters: () {
          ref.read(transactionSearchProvider.notifier).state = '';
          clearAllCategoryFilters(ref);
        },
      );
    }

    return _TransactionContent(transactions: filtered);
  }
}

class _TransactionContent extends StatelessWidget {
  const _TransactionContent({required this.transactions});

  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context) {
    final grouped = <String, List<TransactionModel>>{};
    for (final transaction in transactions) {
      final date = DateTime.tryParse(transaction.date);
      final key = date == null ? '' : Formatters.isoDate(date);
      grouped.putIfAbsent(key, () => []).add(transaction);
    }
    final keys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 110),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final dateKey = keys[index];
              final dayItems = grouped[dateKey]!;
              final dateObj = DateTime.tryParse(dateKey);

              return _DaySection(
                key: ValueKey(dateKey),
                date: dateObj,
                transactions: dayItems,
              );
            }, childCount: keys.length),
          ),
        ),
      ],
    );
  }
}

class _DaySection extends ConsumerWidget {
  const _DaySection({
    super.key,
    required this.date,
    required this.transactions,
  });

  final DateTime? date;
  final List<TransactionModel> transactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';

    // Calculate daily net
    double dailyNet = 0;
    for (final t in transactions) {
      if (t.isIncome || t.isExpense) {
        dailyNet += t.isIncome ? t.amount : -t.amount;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // ── Daily Header ─────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 2),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            runSpacing: 4,
            children: [
              Text(
                date == null ? 'Unknown date' : Formatters.smartDate(date!),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                '${dailyNet >= 0 ? '+' : '-'}${Formatters.dashboardCurrency(dailyNet.abs(), symbol: symbol)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        ...transactions.map(
          (transaction) => TransactionTile(
            key: ValueKey(transaction.id),
            transaction: transaction,
            onTap: transaction.type == 'transfer'
                ? () => showTransferDetails(context, transaction, symbol)
                : () => _openTransaction(context, transaction),
            onDelete: transaction.type == 'transfer'
                ? null
                : () => _deleteTransaction(context, ref, transaction),
            showWalletName: false,
          ),
        ),
      ],
    );
  }

  Future<void> _openTransaction(
    BuildContext context,
    TransactionModel transaction,
  ) async {
    final result = await context.push<String>(
      AppRoutes.transactionEditor,
      extra: transaction,
    );
    if (result == 'saved' && context.mounted) {
      showSuccessSnackBar(context, 'Transaction updated successfully');
    } else if (result == 'deleted' && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
    }
  }

  Future<void> _deleteTransaction(
    BuildContext context,
    WidgetRef ref,
    TransactionModel transaction,
  ) async {
    // Deleting the last item also disposes the entire day section.
    final container = ProviderScope.containerOf(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final userId = ref.read(currentUserIdProvider);
    final notifier = ref.read(transactionsProvider.notifier);
    try {
      await notifier.delete(transaction.id);
      if (!messenger.mounted ||
          container.read(currentUserIdProvider) != userId) {
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Transaction deleted'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              if (!messenger.mounted ||
                  container.read(currentUserIdProvider) != userId) {
                return;
              }
              try {
                await container
                    .read(transactionsProvider.notifier)
                    .add(transaction);
              } catch (_) {
                if (messenger.mounted) {
                  messenger.showSnackBar(
                    const SnackBar(
                      content: Text('Couldn’t restore this transaction.'),
                    ),
                  );
                }
              }
            },
          ),
        ),
      );
    } catch (_) {
      if (messenger.mounted) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Failed to delete transaction')),
        );
      }
    }
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilter, required this.onResetFilters});

  final bool hasFilter;
  final VoidCallback onResetFilters;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasFilter
                    ? Icons.search_off_rounded
                    : Icons.receipt_long_rounded,
                size: 38,
                color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              hasFilter ? 'No matching transactions' : 'No transactions yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilter
                  ? 'Try changing your search terms or clearing your category filters.'
                  : 'Start tracking your spending and earnings to see your financial activity here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            if (hasFilter)
              OutlinedButton.icon(
                onPressed: onResetFilters,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text('Reset filters'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              )
            else
              FilledButton.icon(
                onPressed: () {
                  context.push<void>(AppRoutes.transactionEditor);
                },
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Add transaction'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
