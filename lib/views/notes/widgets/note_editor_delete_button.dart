import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/note_model.dart';
import '../../../providers/note_provider.dart';
import '../../../widgets/app_surfaces.dart';
import '../notes_ui_providers.dart';

class NoteEditorDeleteButton extends ConsumerWidget {
  const NoteEditorDeleteButton({super.key, required this.note});

  final NoteModel note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(
      noteEditorDraftProvider(note).select((draft) => draft.isSaving),
    );
    return IconButton(
      tooltip: 'Delete note',
      icon: const Icon(Icons.delete_outline_rounded),
      onPressed: busy ? null : () => _delete(context, ref),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Delete note?',
      message: '“${note.title}” will be permanently deleted.',
    );
    if (!confirmed || !context.mounted) return;
    final draft = ref.read(noteEditorDraftProvider(note));
    if (draft.isSaving) return;
    ref.read(noteEditorDraftProvider(note).notifier).state = draft.copyWith(
      isSaving: true,
    );
    try {
      await ref.read(notesProvider.notifier).delete(note.id);
      if (context.mounted) Navigator.of(context).pop('deleted');
    } catch (_) {
      if (!context.mounted) return;
      ref.read(noteEditorDraftProvider(note).notifier).state = draft;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Couldn’t delete this note. Try again.')),
      );
    }
  }
}
