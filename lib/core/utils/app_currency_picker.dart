import 'package:currency_picker/currency_picker.dart';
import 'package:flutter/material.dart';

import '../../widgets/app_surfaces.dart';

Future<void> showAppCurrencyPicker({
  required BuildContext context,
  required ValueChanged<Currency> onSelect,
  String? selectedCode,
}) async {
  final choice = await showModalBottomSheet<Currency>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (_) => _CurrencySheet(selectedCode: selectedCode),
  );
  if (context.mounted && choice != null) onSelect(choice);
}

class _CurrencySheet extends StatefulWidget {
  const _CurrencySheet({this.selectedCode});
  final String? selectedCode;
  @override
  State<_CurrencySheet> createState() => _CurrencySheetState();
}

class _CurrencySheetState extends State<_CurrencySheet> {
  late final currencies = CurrencyService().getAll()
    ..sort((a, b) {
      if (a.code == b.code) return 0;
      if (a.code == widget.selectedCode) return -1;
      if (b.code == widget.selectedCode) return 1;
      return a.name.compareTo(b.name);
    });
  String query = '';
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final needle = query.trim().toLowerCase();
    final matches = currencies
        .where(
          (c) => '${c.name} ${c.code} ${c.symbol} ${c.namePlural}'
              .toLowerCase()
              .contains(needle),
        )
        .toList();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * .78,
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              const SliverToBoxAdapter(child: SheetHeader('Choose currency')),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: SearchBox(
                    hint: 'Search by name or code',
                    value: query,
                    onChanged: (v) => setState(() => query = v),
                  ),
                ),
              ),
              if (matches.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('No matching currencies')),
                  ),
                ),
              SliverList.builder(
                itemCount: matches.length,
                itemBuilder: (_, index) {
                  final c = matches[index];
                  final selected = c.code == widget.selectedCode;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    leading: SizedBox(
                      width: 50,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          c.code,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: selected ? theme.colorScheme.primary : null,
                          ),
                        ),
                      ),
                    ),
                    title: Text(c.name, style: theme.textTheme.bodyMedium),
                    trailing: selected
                        ? Icon(
                            Icons.check_rounded,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    selected: selected,
                    onTap: () => Navigator.of(context).pop(c),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
