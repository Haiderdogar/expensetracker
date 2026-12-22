import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/app_snackbars.dart';
import '../../../core/utils/error_handler.dart';
import '../../../providers/category_provider.dart';
import '../../../widgets/app_surfaces.dart';

Future<String?> addCategory(BuildContext context, WidgetRef ref) async {
  final type = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SheetHeader('New category'),
            for (final income in [false, true])
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 5,
                ),
                leading: SurfaceIcon(
                  income ? Icons.south_west_rounded : Icons.north_east_rounded,
                  color: income ? null : Theme.of(sheet).colorScheme.error,
                ),
                title: Text(income ? 'Income category' : 'Expense category'),
                trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                onTap: () =>
                    Navigator.pop(sheet, income ? 'income' : 'expense'),
              ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    ),
  );
  if (type == null || !context.mounted) return null;
  final name = await showNamePrompt(context, title: 'New $type category');
  if (name == null || !context.mounted) return null;
  try {
    await ref
        .read(categoriesProvider.notifier)
        .create(
          name: name,
          type: type,
          icon: type == 'income' ? 'work' : 'shopping_bag',
          color: type == 'income' ? '#22C55E' : '#EF4444',
        );
    if (context.mounted) {
      showSuccessSnackBar(context, 'Category added successfully');
    }
    return type;
  } catch (error) {
    if (context.mounted) showError(context, error);
    return null;
  }
}

Future<String?> showNameDialog(
  BuildContext context,
  String title, {
  String? initialName,
}) => showNamePrompt(context, title: title, initialName: initialName);

Future<bool> confirmDelete(
  BuildContext context,
  String title,
  String message,
) => confirmAction(context, title: title, message: message);
void showError(BuildContext context, Object error) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(ErrorHandler.message(error))));
