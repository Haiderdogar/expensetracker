import 'package:flutter/material.dart';

import '../../../widgets/app_surfaces.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(title),
        child,
        const SizedBox(height: 10),
        const Divider(indent: 20, endIndent: 20),
      ],
    );
  }
}
