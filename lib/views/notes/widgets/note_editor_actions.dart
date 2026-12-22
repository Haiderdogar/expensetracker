import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/note_model.dart';
import '../../../providers/note_provider.dart';
import '../../../widgets/custom_button.dart';
import '../notes_ui_providers.dart';

class NoteEditorSaveActions extends ConsumerWidget {
  const NoteEditorSaveActions({
    super.key,
    required this.note,
    required this.formKey,
  });

  final NoteModel? note;
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaving = ref.watch(
      noteEditorDraftProvider(note).select((draft) => draft.isSaving),
    );
    return CustomButton(
      label: note == null ? 'Save note' : 'Save changes',
      isLoading: isSaving,
      onPressed: () => _save(context, ref),
    );
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    final draft = ref.read(noteEditorDraftProvider(note));
    if (draft.isSaving || !(formKey.currentState?.validate() ?? false)) return;
    ref.read(noteEditorDraftProvider(note).notifier).state = draft.copyWith(
      isSaving: true,
    );
    try {
      await ref
          .read(notesProvider.notifier)
          .save(
            id: note?.id,
            title: draft.title.trim(),
            content: draft.content.trim(),
          );
      if (context.mounted) {
        Navigator.of(context).pop(note == null ? 'created' : 'updated');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Couldn’t save the note. Your edits are still here.'),
          ),
        );
      }
    } finally {
      if (context.mounted) {
        ref.read(noteEditorDraftProvider(note).notifier).state = draft.copyWith(
          isSaving: false,
        );
      }
    }
  }
}
