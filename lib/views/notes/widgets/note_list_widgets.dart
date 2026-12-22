import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../models/note_model.dart';
import '../../../widgets/app_surfaces.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({required this.note, required this.onTap, super.key});
  final NoteModel note;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final time = note.updatedAt.toLocal();
    final now = DateTime.now();
    final date = DateUtils.isSameDay(time, now)
        ? DateFormat.jm().format(time)
        : time.year == now.year
        ? DateFormat.MMMd().format(time)
        : DateFormat.yMMMd().format(time);
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        note.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontSize: 17,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(date, style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  note.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const Divider(indent: 20, endIndent: 20),
        ],
      ),
    );
  }
}

class NotesMessage extends StatelessWidget {
  const NotesMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });
  final IconData icon;
  final String title, message;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 42),
      child: Column(
        children: [
          SurfaceIcon(icon, size: 54),
          const SizedBox(height: 18),
          Text(
            title,
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
