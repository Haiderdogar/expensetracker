import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/note_model.dart';
import 'note_content_field.dart';
import 'note_editor_actions.dart';
import 'note_title_field.dart';

class NoteEditorForm extends StatefulWidget {
  const NoteEditorForm({super.key, this.note});
  final NoteModel? note;
  @override
  State<NoteEditorForm> createState() => _NoteEditorFormState();
}

class _NoteEditorFormState extends State<NoteEditorForm> {
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    final note = widget.note;
    return Form(
      key: _formKey,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(top: 18, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (note != null) ...[
                    Text(
                      'Edited ${DateFormat.yMMMd().add_jm().format(note.updatedAt.toLocal())}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                  ],
                  NoteTitleField(note: note),
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 18),
                  NoteContentField(note: note),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          NoteEditorSaveActions(note: note, formKey: _formKey),
        ],
      ),
    );
  }
}
