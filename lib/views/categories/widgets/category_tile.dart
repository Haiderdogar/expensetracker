import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_snackbars.dart';
import '../../../core/utils/category_utils.dart';
import '../../../models/category_model.dart';
import '../../../providers/category_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../../../widgets/category_badge.dart';
import 'category_management_dialogs.dart';

class CategoryTile extends ConsumerWidget {
  const CategoryTile({super.key, required this.category});

  final CategoryModel category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 8),
      child: Row(
        children: [
          CategoryBadge(
            icon: categoryIconFromName(category.icon),
            color: categoryColorFromHex(category.color),
            size: 40,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (category.isHidden ||
                    category.isArchived ||
                    !category.isBuiltIn)
                  Text(
                    category.isHidden
                        ? 'Hidden'
                        : category.isArchived
                        ? 'Archived'
                        : 'Custom',
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Options for ${category.name}',
            icon: const Icon(Icons.more_vert_rounded, size: 21),
            onSelected: (action) => _categoryAction(context, ref, action),
            itemBuilder: (_) => [
              if (category.isBuiltIn)
                PopupMenuItem(
                  value: category.isHidden ? 'unhide' : 'hide',
                  child: category.isHidden
                      ? const MenuAction(
                          Icons.visibility_outlined,
                          'Show category',
                        )
                      : const MenuAction(
                          Icons.visibility_off_outlined,
                          'Hide category',
                        ),
                )
              else if (category.isArchived)
                const PopupMenuItem(
                  value: 'restore',
                  child: MenuAction(Icons.restore_rounded, 'Restore'),
                )
              else ...[
                const PopupMenuItem(
                  value: 'edit',
                  child: MenuAction(Icons.edit_outlined, 'Rename'),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: MenuAction(
                    Icons.delete_outline_rounded,
                    'Delete',
                    destructive: true,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _categoryAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    if (action == 'hide' || action == 'unhide') {
      try {
        await ref
            .read(categoriesProvider.notifier)
            .setBuiltInHidden(category.id, hidden: action == 'hide');
        if (context.mounted) {
          showSuccessSnackBar(
            context,
            action == 'hide'
                ? 'Category hidden on this device'
                : 'Category shown on this device',
          );
        }
      } catch (error) {
        if (context.mounted) showError(context, error);
      }
      return;
    }
    if (action == 'restore') {
      try {
        await ref
            .read(categoriesProvider.notifier)
            .updateCategory(category.copyWith(isArchived: false));
        if (context.mounted) {
          showSuccessSnackBar(context, 'Category restored successfully');
        }
      } catch (error) {
        if (context.mounted) showError(context, error);
      }
      return;
    }
    if (action == 'edit') {
      final name = await showNameDialog(
        context,
        'Edit category',
        initialName: category.name,
      );
      if (name == null || !context.mounted) return;
      try {
        await ref
            .read(categoriesProvider.notifier)
            .updateCategory(category.copyWith(name: name));
        if (context.mounted) {
          showSuccessSnackBar(context, 'Category updated successfully');
        }
      } catch (error) {
        if (context.mounted) showError(context, error);
      }
      return;
    }
    final ok = await confirmDelete(
      context,
      'Delete ${category.name}?',
      'This will not delete any transactions or budgets. If this category is in use, it will be archived so it remains visible in your history.',
    );
    if (!ok || !context.mounted) return;
    try {
      final wasArchived = await ref
          .read(categoriesProvider.notifier)
          .delete(category.id);
      if (context.mounted) {
        showSuccessSnackBar(
          context,
          wasArchived
              ? 'Category archived; transaction history is preserved'
              : 'Category deleted successfully',
        );
      }
    } catch (error) {
      if (context.mounted) showError(context, error);
    }
  }
}
