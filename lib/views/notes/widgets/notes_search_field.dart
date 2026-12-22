import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../widgets/app_surfaces.dart';
import '../notes_ui_providers.dart';

class NotesSearchField extends ConsumerWidget {
  const NotesSearchField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SearchBox(
      hint: 'Search notes',
      value: ref.watch(notesSearchQueryProvider),
      onChanged: (value) =>
          ref.read(notesSearchQueryProvider.notifier).state = value,
    );
  }
}
