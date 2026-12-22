import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/utils/category_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../features/wallet_currency/providers/wallet_provider.dart';
import '../../../models/category_model.dart';
import '../../../models/transaction_model.dart';
import '../../../models/wallet_model.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/category_provider.dart';

class TransactionTile extends ConsumerWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
    this.showWalletName = true,
    this.hideAmount = false,
  });

  final TransactionModel transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showWalletName, hideAmount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final wallets = ref.watch(walletsProvider).value ?? const [];
    final symbol = ref.watch(currencySymbolProvider).value ?? '\$';

    final category = _categoryFor(categories, transaction.categoryId);
    final wallet = showWalletName
        ? _walletFor(wallets, transaction.walletId)
        : null;

    final color = category == null
        ? AppColors.gray400
        : categoryColorFromHex(category.color);
    final icon = category == null
        ? Icons.receipt_rounded
        : categoryIconFromName(category.icon);

    final dateTime = DateTime.tryParse(transaction.date);
    final timeStr = dateTime != null ? DateFormat.jm().format(dateTime) : '';

    final income = transaction.isIncome;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final subtitle = [
      if (category != null &&
          transaction.title.isNotEmpty &&
          category.name != transaction.title)
        category.name,
      if (wallet != null) wallet.name,
      if (timeStr.isNotEmpty) timeStr,
    ].join(' · ');
    final tileContent = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
      child: Material(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(17),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 21),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.title.isNotEmpty
                            ? transaction.title
                            : category?.name ?? 'Transaction',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              subtitle,
                              style: Theme.of(context).textTheme.bodySmall,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (transaction.note?.trim().isNotEmpty == true) ...[
                            const SizedBox(width: 3),
                            Icon(
                              Icons.notes_rounded,
                              color: scheme.onSurfaceVariant,
                              size: 14,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * .34,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      hideAmount
                          ? '••••'
                          : '${income ? "+" : "-"}${Formatters.dashboardCurrency(transaction.amount, symbol: symbol)}',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: income
                            ? (dark
                                  ? const Color(0xff70e9c6)
                                  : const Color(0xff007856))
                            : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (onDelete != null) {
      return Dismissible(
        key: Key('tx_${transaction.id}'),
        direction: DismissDirection.endToStart,
        confirmDismiss: (_) async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Delete transaction?'),
              content: Text(
                'Are you sure you want to delete this ${transaction.isIncome ? 'income' : 'expense'} transaction of ${Formatters.dashboardCurrency(transaction.amount, symbol: symbol)}?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: AppColors.expenseRed),
                  ),
                ),
              ],
            ),
          );
          if (confirmed == true) {
            onDelete!();
            return true;
          }
          return false;
        },
        background: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.expenseRed.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete_outline_rounded, color: AppColors.expenseRed),
              SizedBox(width: 8),
              Text(
                'Delete',
                style: TextStyle(
                  color: AppColors.expenseRed,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        child: tileContent,
      );
    }

    return tileContent;
  }
}

CategoryModel? _categoryFor(
  List<CategoryModel>? categories,
  String categoryId,
) {
  if (categories == null) return null;
  for (final category in categories) {
    if (category.id == categoryId) return category;
  }
  return null;
}

WalletModel? _walletFor(List<WalletModel>? wallets, String walletId) {
  if (wallets == null) return null;
  for (final wallet in wallets) {
    if (wallet.id == walletId) return wallet;
  }
  return null;
}
