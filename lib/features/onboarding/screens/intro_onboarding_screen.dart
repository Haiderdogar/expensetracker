import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_startup.dart';
import '../../../core/constants/app_strings.dart';
import '../../../providers/database_provider.dart';
import '../../../widgets/expensee_motion.dart';
import '../providers/intro_providers.dart';

class IntroOnboardingScreen extends ConsumerWidget {
  const IntroOnboardingScreen({super.key});

  static const pages = [
    (MoneyScene.wallet, AppStrings.introTrackTitle, AppStrings.introTrackBody),
    (MoneyScene.goal, AppStrings.introBudgetTitle, AppStrings.introBudgetBody),
    (
      MoneyScene.insights,
      AppStrings.introInsightsTitle,
      AppStrings.introInsightsBody,
    ),
  ];
  Future<void> _complete(BuildContext context, WidgetRef ref) async {
    if (ref.read(introCompletingProvider)) return;
    ref.read(introCompletingProvider.notifier).setCompleting(true);
    try {
      await ref.read(secureStorageProvider).setIntroOnboardingSeen();
      if (context.mounted) ref.invalidate(appStartupControllerProvider);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save your progress. Try again.'),
          ),
        );
      }
    } finally {
      if (context.mounted) {
        ref.read(introCompletingProvider.notifier).setCompleting(false);
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(introPageIndexProvider);
    final busy = ref.watch(introCompletingProvider);
    final controller = ref.watch(introPageControllerProvider);
    final last = page == pages.length - 1;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colors.primary.withValues(alpha: .13),
              theme.scaffoldBackgroundColor,
            ],
            stops: const [0, .76],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 14, 0),
                child: Row(
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text('Expensee', style: theme.textTheme.titleMedium),
                    const Spacer(),
                    Visibility(
                      visible: !last,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: TextButton(
                        onPressed: busy ? null : () => _complete(context, ref),
                        child: const Text('Skip'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: controller,
                  itemCount: pages.length,
                  onPageChanged: ref
                      .read(introPageIndexProvider.notifier)
                      .setIndex,
                  itemBuilder: (context, i) {
                    final (scene, title, body) = pages[i];
                    return LayoutBuilder(
                      builder: (context, box) {
                        final size = (box.maxHeight * .55).clamp(130.0, 348.0);
                        return SingleChildScrollView(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: box.maxHeight,
                            ),
                            child: Center(
                              child: Container(
                                constraints: const BoxConstraints(
                                  maxWidth: 480,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 16,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox.square(
                                      dimension: size,
                                      child: OrbitArt(scene, active: page == i),
                                    ),
                                    const SizedBox(height: 24),
                                    Text(
                                      title,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.headlineMedium
                                          ?.copyWith(
                                            fontSize: 32,
                                            height: 1.16,
                                          ),
                                    ),
                                    const SizedBox(height: 14),
                                    Text(
                                      body,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                            height: 1.55,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Row(
                    children: [
                      Semantics(
                        label: 'Page ${page + 1} of ${pages.length}',
                        child: Row(
                          children: [
                            for (int i = 0; i < pages.length; i++)
                              AnimatedContainer(
                                duration: motionTime(context, 240),
                                width: i == page ? 28 : 8,
                                height: 8,
                                margin: const EdgeInsets.only(right: 6),
                                decoration: BoxDecoration(
                                  color: i == page
                                      ? colors.primary
                                      : colors.outlineVariant,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      const Spacer(),
                      Flexible(
                        flex: 5,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(148, 54),
                          ),
                          iconAlignment: IconAlignment.end,
                          onPressed: busy
                              ? null
                              : () {
                                  if (last) {
                                    _complete(context, ref);
                                    return;
                                  }
                                  if (MediaQuery.disableAnimationsOf(context)) {
                                    controller.jumpToPage(page + 1);
                                    return;
                                  }
                                  controller.nextPage(
                                    duration: const Duration(milliseconds: 430),
                                    curve: Curves.easeOutCubic,
                                  );
                                },
                          label: Text(
                            last ? AppStrings.continueLabel : AppStrings.next,
                          ),
                          icon: busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
