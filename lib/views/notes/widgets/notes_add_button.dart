import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/app_snackbars.dart';
import '../notes_ui_providers.dart';

class NotesAddButton extends StatelessWidget {
  const NotesAddButton({super.key});

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => _openEditor(context),
      icon: const Icon(Icons.add_rounded),
      label: const Text('New'),
    );
  }

  Future<void> _openEditor(BuildContext context) async {
    final result = await context.push<String>(AppRoutes.noteEditor);
    if (result == 'created' && context.mounted) {
      ProviderScope.containerOf(
        context,
        listen: false,
      ).invalidate(notesSearchQueryProvider);
      showSuccessSnackBar(context, 'Note added');
    }
  }
}
