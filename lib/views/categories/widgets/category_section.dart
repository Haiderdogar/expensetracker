import 'package:flutter/material.dart';

import '../../../models/category_model.dart';
import 'category_tile.dart';

class CategorySection extends StatelessWidget {
  const CategorySection({
    super.key,
    required this.title,
    required this.categories,
  });
  final String title;
  final List<CategoryModel> categories;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 8),
          child: Row(
            children: [
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              Text('${categories.length}', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        for (final category in categories) ...[
          if (category != categories.first)
            const Divider(indent: 74, endIndent: 20),
          CategoryTile(key: ValueKey(category.id), category: category),
        ],
      ],
    );
  }
}
