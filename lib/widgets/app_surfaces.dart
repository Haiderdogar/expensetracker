import 'package:flutter/material.dart';

class SheetHeader extends StatelessWidget {
  const SheetHeader(this.title, {super.key, this.subtitle, this.onClose});
  final String title;
  final String? subtitle;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 36,
            height: 4,
            margin: const EdgeInsets.only(top: 10, bottom: 6),
            decoration: BoxDecoration(
              color: theme.colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 20, right: 8, bottom: 8),
          child: Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleLarge)),
              IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: onClose ?? () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 22),
              ),
            ],
          ),
        ),
        if (subtitle != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text(
              subtitle!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
      ],
    );
  }
}

class SurfaceIcon extends StatelessWidget {
  const SurfaceIcon(this.icon, {super.key, this.color, this.size = 42});
  final IconData icon;
  final Color? color;
  final double size;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color?.withValues(alpha: .1) ?? scheme.primaryContainer,
      ),
      child: Icon(icon, size: size * .52, color: color ?? scheme.primary),
    );
  }
}

class ActionDialog extends StatelessWidget {
  const ActionDialog({
    super.key,
    required this.icon,
    required this.title,
    required this.child,
    required this.confirm,
    required this.onConfirm,
    this.destructive = false,
    this.cancel = 'Cancel',
    this.onCancel,
  });
  final IconData icon;
  final String title;
  final Widget child;
  final String confirm;
  final VoidCallback? onConfirm;
  final String cancel;
  final VoidCallback? onCancel;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AlertDialog(
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SurfaceIcon(icon, color: destructive ? scheme.error : null, size: 46),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
      contentPadding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
      content: child,
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 20, 20),
      actionsOverflowButtonSpacing: 6,
      actions: [
        TextButton(
          onPressed: onCancel ?? () => Navigator.pop(context),
          child: Text(cancel),
        ),
        FilledButton(
          onPressed: onConfirm,
          style: FilledButton.styleFrom(
            minimumSize: const Size(92, 46),
            backgroundColor: destructive ? scheme.error : null,
            foregroundColor: destructive ? scheme.onError : null,
          ),
          child: Text(confirm),
        ),
      ],
    );
  }
}

Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Delete',
  IconData icon = Icons.delete_outline_rounded,
  bool destructive = true,
}) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => ActionDialog(
          title: title,
          icon: icon,
          destructive: destructive,
          confirm: confirm,
          onCancel: () => Navigator.pop(dialogContext, false),
          onConfirm: () => Navigator.pop(dialogContext, true),
          child: Text(message),
        ),
      ) ??
      false;
}

Future<String?> showNamePrompt(
  BuildContext context, {
  required String title,
  String? initialName,
}) {
  final key = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) {
      void submit() {
        if (key.currentState!.validate()) key.currentState!.save();
      }

      return ActionDialog(
        title: title,
        icon: Icons.label_outline_rounded,
        confirm: initialName == null ? 'Create' : 'Save',
        onConfirm: submit,
        child: Form(
          key: key,
          child: Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextFormField(
              initialValue: initialName,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => submit(),
              decoration: const InputDecoration(labelText: 'Category name'),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter a name' : null,
              onSaved: (value) => Navigator.pop(dialogContext, value!.trim()),
            ),
          ),
        ),
      );
    },
  );
}

class MenuAction extends StatelessWidget {
  const MenuAction(
    this.icon,
    this.label, {
    super.key,
    this.destructive = false,
  });
  final IconData icon;
  final String label;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = destructive ? scheme.error : scheme.onSurface;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            label,
            style: TextStyle(color: color, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 22, 20, 8),
    child: Text(label, style: Theme.of(context).textTheme.titleMedium),
  );
}

class SearchBox extends StatefulWidget {
  const SearchBox({
    super.key,
    required this.hint,
    required this.onChanged,
    this.value = '',
  });
  final String hint;
  final String value;
  final ValueChanged<String> onChanged;
  @override
  State<SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<SearchBox> {
  late final controller = TextEditingController(text: widget.value);
  @override
  void didUpdateWidget(SearchBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value && widget.value != controller.text) {
      controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    textInputAction: TextInputAction.search,
    onChanged: widget.onChanged,
    decoration: InputDecoration(
      hintText: widget.hint,
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon: ValueListenableBuilder(
        valueListenable: controller,
        builder: (_, value, child) => value.text.isEmpty
            ? const SizedBox.shrink()
            : IconButton(
                tooltip: 'Clear search',
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () {
                  controller.clear();
                  widget.onChanged('');
                },
              ),
      ),
    ),
  );
}
