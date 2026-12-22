import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/note_model.dart';
import '../../widgets/app_surfaces.dart';
import 'notes_ui_providers.dart';
import 'widgets/note_editor_delete_button.dart';
import 'widgets/note_editor_form.dart';

class NoteEditorScreen extends ConsumerWidget {
  const NoteEditorScreen({super.key, this.note});

  final NoteModel? note;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(noteEditorDraftProvider(note));
    final changed =
        draft.title != (note?.title ?? '') ||
        draft.content != (note?.content ?? '');
    return PopScope<Object?>(
      canPop: !changed && !draft.isSaving,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || draft.isSaving || !changed) return;
        final discard = await confirmAction(
          context,
          title: 'Discard changes?',
          message: 'Your unsaved edits will be lost.',
          confirm: 'Discard',
          icon: Icons.edit_off_outlined,
        );
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            tooltip: 'Back',
            onPressed: draft.isSaving
                ? null
                : () => Navigator.of(context).maybePop(),
          ),
          title: Text(note == null ? 'New note' : 'Edit note'),
          actions: note == null
              ? null
              : [NoteEditorDeleteButton(note: note!), const SizedBox(width: 6)],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: NoteEditorForm(note: note),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
