import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/note_model.dart';
import '../notes_ui_providers.dart';
import 'note_editor_input_decoration.dart';

class NoteContentField extends ConsumerWidget {
  const NoteContentField({super.key, this.note});

  final NoteModel? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(
      noteEditorDraftProvider(note).select((draft) => draft.content),
    );
    final colors = Theme.of(context).colorScheme;
    return TextFormField(
      readOnly: ref.watch(
        noteEditorDraftProvider(note).select((draft) => draft.isSaving),
      ),
      initialValue: content,
      maxLines: null,
      minLines: 12,
      textCapitalization: TextCapitalization.sentences,
      textAlignVertical: TextAlignVertical.top,
      style: TextStyle(fontSize: 16, height: 1.65, color: colors.onSurface),
      onChanged: (value) {
        final draft = ref.read(noteEditorDraftProvider(note));
        ref.read(noteEditorDraftProvider(note).notifier).state = draft.copyWith(
          content: value,
        );
      },
      validator: (value) => value == null || value.trim().isEmpty
          ? 'Please write some note content'
          : null,
      decoration: noteEditorInputDecoration(context, hint: 'Write a note…'),
    );
  }
}
