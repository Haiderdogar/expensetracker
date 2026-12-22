import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/utils/app_snackbars.dart';
import '../../../models/note_model.dart';
import '../../../providers/note_provider.dart';
import '../notes_ui_providers.dart';
import 'note_list_widgets.dart';

class NotesList extends ConsumerWidget {
  const NotesList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(notesProvider);
    final query = ref.watch(notesSearchQueryProvider).trim().toLowerCase();

    if (notes.isLoading && !notes.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    if (notes.hasError && !notes.hasValue) {
      return NotesMessage(
        icon: Icons.cloud_off_rounded,
        title: 'Notes are unavailable',
        message: 'Check your connection and try again.',
        action: TextButton.icon(
          onPressed: () => ref.read(notesProvider.notifier).refresh(),
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Try again'),
        ),
      );
    }

    final items = notes.value ?? [];
    final results = _filter(items, query).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return _NotesContent(notes: results, searching: query.isNotEmpty);
  }

  List<NoteModel> _filter(List<NoteModel> notes, String query) {
    if (query.isEmpty) return notes;
    return notes.where((note) {
      final matchesTitle = note.title.toLowerCase().contains(query);
      final matchesContent = note.content.toLowerCase().contains(query);
      return matchesTitle || matchesContent;
    }).toList();
  }
}

class _NotesContent extends StatelessWidget {
  const _NotesContent({required this.notes, required this.searching});
  final bool searching;

  final List<NoteModel> notes;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () {
        final container = ProviderScope.containerOf(context);
        return container.read(notesProvider.notifier).refresh();
      },
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 36),
        itemCount: notes.length + 1,
        itemBuilder: (context, index) {
          if (notes.isEmpty) {
            return NotesMessage(
              icon: searching ? Icons.search_off_rounded : Icons.notes_rounded,
              title: searching ? 'No matching notes' : 'No notes yet',
              message: searching
                  ? 'Try another title or phrase.'
                  : 'Tap New to save a reminder, shopping list or payment detail.',
            );
          }
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      searching ? 'Results' : 'Recently edited',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${notes.length}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }
          final note = notes[index - 1];
          return NoteCard(
            key: ValueKey(note.id),
            note: note,
            onTap: () => _openEditor(context, note),
          );
        },
      ),
    );
  }

  Future<void> _openEditor(BuildContext context, NoteModel note) async {
    final result = await context.push<String>(
      AppRoutes.noteEditor,
      extra: note,
    );
    if (result == 'deleted' && context.mounted) {
      showSuccessSnackBar(context, 'Note deleted');
    }
    if (result == 'updated' && context.mounted) {
      showSuccessSnackBar(context, 'Note updated successfully');
    }
  }
}
