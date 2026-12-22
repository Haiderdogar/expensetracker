import 'package:expensetracker/features/app_lock/widgets/lock_setup_actions.dart';
import 'package:expensetracker/features/app_lock/widgets/lock_setup_content.dart';
import 'package:flutter/material.dart';

class LockSetupScreen extends StatelessWidget {
  const LockSetupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: CustomScrollView(
              slivers: const [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(24, 24, 24, 28),
                  sliver: SliverToBoxAdapter(child: LockSetupContent()),
                ),
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(24, 0, 24, 14),
                      child: LockSetupActions(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
