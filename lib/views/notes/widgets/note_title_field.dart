import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/note_model.dart';
import '../notes_ui_providers.dart';
import 'note_editor_input_decoration.dart';

class NoteTitleField extends ConsumerWidget {
  const NoteTitleField({super.key, this.note, this.textColor});

  final NoteModel? note;
  final Color? textColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title = ref.watch(
      noteEditorDraftProvider(note).select((draft) => draft.title),
    );
    final colors = Theme.of(context).colorScheme;
    final color = textColor ?? colors.onSurface;
    return TextFormField(
      readOnly: ref.watch(
        noteEditorDraftProvider(note).select((draft) => draft.isSaving),
      ),
      initialValue: title,
      maxLines: null,
      minLines: 1,
      textInputAction: TextInputAction.next,
      keyboardType: TextInputType.text,
      textCapitalization: TextCapitalization.sentences,
      style: TextStyle(
        fontWeight: FontWeight.w600,
        color: color,
        fontSize: 26,
        letterSpacing: -.7,
      ),
      onChanged: (value) {
        final draft = ref.read(noteEditorDraftProvider(note));
        ref.read(noteEditorDraftProvider(note).notifier).state = draft.copyWith(
          title: value,
        );
      },
      validator: (value) =>
          value == null || value.trim().isEmpty ? 'Please enter a title' : null,
      decoration: noteEditorInputDecoration(
        context,
        hint: 'Title',
        isTitle: true,
      ),
    );
  }
}
