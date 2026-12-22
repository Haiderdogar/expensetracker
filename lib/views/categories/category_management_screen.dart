import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'widgets/category_management_body.dart';
import 'widgets/category_management_dialogs.dart';

class CategoryManagementScreen extends ConsumerStatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  ConsumerState<CategoryManagementScreen> createState() => _ManagementState();
}

class _ManagementState extends ConsumerState<CategoryManagementScreen> {
  String initialType = 'expense';
  int revision = 0;
  Future<void> _add() async {
    FocusScope.of(context).unfocus();
    final type = await addCategory(context, ref);
    if (type == null || !mounted) return;
    // Reset the search and show the right tab for the new category.
    setState(() {
      initialType = type;
      revision++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Categories'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          TextButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add_rounded, size: 20),
            label: const Text('Add'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: CategoryManagementBody(
          key: ValueKey(revision),
          initialType: initialType,
        ),
      ),
    );
  }
}
