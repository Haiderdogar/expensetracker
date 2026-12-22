import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_strings.dart';
import 'widgets/notes_add_button.dart';
import 'widgets/notes_list.dart';
import 'widgets/notes_refresh_button.dart';
import 'widgets/notes_search_field.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: context.pop,
              )
            : null,
        title: const Text(AppStrings.notes),
        actions: const [
          NotesRefreshButton(),
          NotesAddButton(),
          SizedBox(width: 8),
        ],
      ),

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: const Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: NotesSearchField(),
                ),
                SizedBox(height: 6),
                Expanded(child: NotesList()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
