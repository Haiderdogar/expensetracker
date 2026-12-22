import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/app_surfaces.dart';
import '../../widgets/expensee_motion.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  const PrivacyPolicyScreen({super.key});
  @override
  State<PrivacyPolicyScreen> createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen> {
  final anchors = List.generate(_sections.length, (_) => GlobalKey());
  Future<void> _jump() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(sheet).height * .8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SheetHeader('Policy contents'),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(bottom: 18),
                  itemCount: _sections.length,
                  itemBuilder: (_, i) => ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                    leading: Icon(_sections[i].icon, size: 22),
                    title: Text(_sections[i].title),
                    onTap: () => Navigator.pop(sheet, i),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    final target = anchors[selected].currentContext;
    if (target != null && target.mounted) {
      await Scrollable.ensureVisible(
        target,
        duration: motionTime(context, 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? BackButton(onPressed: () => context.pop())
            : null,
        title: const Text('Privacy policy'),
        actions: [
          IconButton(
            tooltip: 'Policy contents',
            onPressed: _jump,
            icon: const Icon(Icons.format_list_bulleted_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              child: SelectionArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Effective date: 19 November 2026',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'We are committed to protecting your personal and financial information.',
                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                    ),
                    const SizedBox(height: 10),
                    TextButton.icon(
                      onPressed: _jump,
                      style: TextButton.styleFrom(padding: EdgeInsets.zero),
                      icon: const Icon(Icons.expand_more_rounded),
                      label: const Text('Jump to section'),
                    ),
                    for (final (index, section) in _sections.indexed) ...[
                      const Divider(),
                      Padding(
                        key: anchors[index],
                        padding: const EdgeInsets.only(top: 24, bottom: 14),
                        child: Semantics(
                          header: true,
                          child: Text(
                            section.title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 20,
                            ),
                          ),
                        ),
                      ),
                      _RichContent(
                        content: section.content,
                        theme: theme,
                        colors: theme.colorScheme,
                      ),
                      const SizedBox(height: 28),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section {
  const _Section({
    required this.title,
    required this.icon,
    required this.content,
  });
  final String title, content;
  final IconData icon;
}

const _sections = [
  _Section(
    icon: Icons.info_outline_rounded,
    title: '1. Information We Collect',
    content:
        'We collect only the information necessary to provide '
        'you with a personalised expense‑tracking experience:\n\n'
        '• **Account data** – Your name and email address obtained '
        'through Google Sign-In.\n\n'
        '• **Financial data** – Transactions, categories, budgets, '
        'and notes that you manually enter into the app.\n\n'
        '• **Device data** – Anonymous crash reports and basic '
        'performance metrics to help us improve stability.\n\n'
        '• **Advertising data** – Google AdMob may collect device '
        'identifiers, IP address, approximate location derived from '
        'IP address, and ad interactions to deliver and measure ads '
        'and help prevent fraud. Ad personalisation depends on '
        'applicable consent choices.',
  ),

  _Section(
    icon: Icons.storage_outlined,
    title: '2. How We Store Your Data',
    content:
        'Your financial data is stored primarily on your device '
        'using an encrypted local database. When you are online, '
        'data is synchronised to your private Firestore document, '
        'which is accessible only by your authenticated account.\n\n'
        'We never sell, rent, or share your personal financial data '
        'with third parties.',
  ),

  _Section(
    icon: Icons.lock_outline_rounded,
    title: '3. Data Security',
    content:
        'We implement industry‑standard safeguards to protect '
        'your information:\n\n'
        '• Local data is encrypted using SQLite encryption.\n\n'
        '• Cloud data is protected by Firebase Security Rules that '
        'strictly limit access to your own user ID.\n\n'
        '• Optional PIN and biometric locks add an additional layer '
        'of protection on your device.\n\n'
        'No security system is completely impenetrable, but we are '
        'committed to keeping your data as safe as possible.',
  ),

  _Section(
    icon: Icons.people_outline_rounded,
    title: '4. Third-Party Services',
    content:
        'This app integrates with the following third-party '
        'services, each governed by their own privacy policies:\n\n'
        '• **Google Sign-In** – Used for account authentication.\n\n'
        '• **Firebase / Firestore** – Used for cloud storage and '
        'real-time synchronisation.\n\n'
        '• **Firebase Crashlytics** – Used for anonymous crash '
        'reporting to improve app stability.\n\n'
        '• **Google AdMob** – Used to display and measure banner '
        'advertising. Google processes advertising data under its '
        'privacy policy: https://policies.google.com/privacy. '
        'Your transactions, budgets, and notes are not sent to AdMob.',
  ),

  _Section(
    icon: Icons.manage_accounts_outlined,
    title: '5. Your Rights & Control',
    content:
        'You are in full control of your data at all times:\n\n'
        '• **Export** – Export all your data as a file from Settings.\n\n'
        '• **Delete records** – Deleting a transaction, category, or budget '
        'removes it from both local storage and the cloud.\n\n'
        '• **Log out** – Logging out stops cloud sync. '
        'Your local data remains on-device until you uninstall the app.\n\n'
        '• **Delete Account** – You can permanently delete your account '
        'and all associated data directly from Settings → Account. '
        'This removes everything — see Section 5a for full details.\n\n'
        '• **Ad privacy choices** – Where required, you can review '
        'or change your advertising consent in Settings → Privacy → '
        'Ad privacy choices. A consent form is shown before ads '
        'when required for your location.',
  ),

  _Section(
    icon: Icons.delete_forever_rounded,
    title: '5a. Account Deletion',
    content:
        'You may permanently delete your account at any time from '
        '**Settings → Account → Delete Account**.\n\n'
        '**What is deleted:**\n\n'
        '• All transactions, categories, budgets, wallets, and notes '
        'stored in the cloud (Firestore).\n\n'
        '• Your Google profile information saved in the app.\n\n'
        '• Your Firebase Authentication account.\n\n'
        '• All local app data and security credentials (PIN, biometric) '
        'stored on your device.\n\n'
        '**How deletion works:**\n\n'
        'For your security, deletion requires you to re-verify your '
        'Google account. You will also be asked to type the word '
        '"DELETE" to confirm — this prevents accidental account loss.\n\n'
        '**⚠ This action is irreversible.** Once confirmed, your data '
        'cannot be recovered. We recommend exporting your data first '
        'if you wish to keep a local copy.\n\n'
        'If deletion fails due to a network issue, your account and '
        'data remain intact and you may try again.',
  ),

  _Section(
    icon: Icons.child_care_outlined,
    title: "6. Children's Privacy",
    content:
        'This app is not directed at children under the age of '
        '13. We do not knowingly collect personal information from '
        'children. If you believe a child has provided us with '
        'personal information, please contact us so we can remove it.',
  ),

  _Section(
    icon: Icons.update_rounded,
    title: '7. Changes to This Policy',
    content:
        'We may update this Privacy Policy from time to time. '
        'When we do, the "Effective date" at the top of the page '
        'will be revised. Continued use of the app after changes '
        'constitutes your acceptance of the updated policy.',
  ),

  _Section(
    icon: Icons.mail_outline_rounded,
    title: '8. Contact Us',
    content:
        'If you have any questions or concerns about this '
        'Privacy Policy or the way we handle your data, please '
        'reach out to us at:\n\n'
        'support@expensee.app',
  ),
];

class _RichContent extends StatelessWidget {
  const _RichContent({
    required this.content,
    required this.theme,
    required this.colors,
  });

  final String content;
  final ThemeData theme;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final baseStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      color: colors.onSurfaceVariant,
      height: 1.6,
      letterSpacing: 0.1,
    );

    // Split by **...** and build TextSpans
    final parts = content.split('**');
    final spans = <TextSpan>[];
    for (var i = 0; i < parts.length; i++) {
      if (i.isOdd) {
        // Bold segment
        spans.add(
          TextSpan(
            text: parts[i],
            style: baseStyle?.copyWith(
              fontWeight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
        );
      } else {
        spans.add(TextSpan(text: parts[i]));
      }
    }

    return Text.rich(TextSpan(style: baseStyle, children: spans));
  }
}
