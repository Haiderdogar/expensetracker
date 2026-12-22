import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_strings.dart';
import '../../core/utils/global_keys.dart';
import 'analytics_data_providers.dart';
import 'analytics_filters_provider.dart';
import 'widgets/analytics_category_section.dart';
import 'widgets/analytics_custom_date_range.dart';
import 'widgets/analytics_summary_cards.dart';
import 'widgets/analytics_time_range_filter.dart';
import 'widgets/analytics_trend_section.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => appShellScaffoldKey.currentState?.openDrawer(),
        ),
        title: const Text(AppStrings.analytics),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 110),
        children: const [
          _AnalyticsTimeRangeSection(),
          _AnalyticsCustomRangeSection(),
          AnalyticsSummaryCards(),
          AnalyticsCategorySection(),
          AnalyticsTrendSection(),
        ],
      ),
    );
  }
}

class _AnalyticsTimeRangeSection extends ConsumerWidget {
  const _AnalyticsTimeRangeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(analyticsFilterProvider);
    final accountCreatedAt = ref.watch(accountCreatedAtProvider).value;

    return AnalyticsTimeRangeFilter(
      selected: filter.timeRange,
      onChanged: (range) {
        ref.read(pieChartTouchedIndexProvider.notifier).state = null;
        if (range == 'custom' && accountCreatedAt != null) {
          ref
              .read(analyticsFilterProvider.notifier)
              .setCustomRange(
                filter.customStartDate ?? accountCreatedAt,
                filter.customEndDate ?? DateTime.now(),
              );
        } else {
          ref.read(analyticsFilterProvider.notifier).setTimeRange(range);
        }
      },
    );
  }
}

class _AnalyticsCustomRangeSection extends ConsumerWidget {
  const _AnalyticsCustomRangeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(analyticsFilterProvider);
    final accountCreatedAt = ref.watch(accountCreatedAtProvider).value;
    final isCustom = filter.timeRange == 'custom';
    if (!isCustom || accountCreatedAt == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: AnalyticsCustomDateRange(
        startDate: filter.customStartDate ?? accountCreatedAt,
        endDate: filter.customEndDate ?? DateTime.now(),
        onStartDateTap: () => _pickDate(
          context: context,
          ref: ref,
          filter: filter,
          accountCreatedAt: accountCreatedAt,
          isStart: true,
        ),
        onEndDateTap: () => _pickDate(
          context: context,
          ref: ref,
          filter: filter,
          accountCreatedAt: accountCreatedAt,
          isStart: false,
        ),
      ),
    );
  }

  Future<void> _pickDate({
    required BuildContext context,
    required WidgetRef ref,
    required AnalyticsFilter filter,
    required DateTime accountCreatedAt,
    required bool isStart,
  }) async {
    final now = DateUtils.dateOnly(DateTime.now());
    final accountDay = DateUtils.dateOnly(accountCreatedAt);
    final firstDay = accountDay.isAfter(now) ? now : accountDay;
    final end = DateUtils.dateOnly(filter.customEndDate ?? now);
    final endDate = end.isAfter(now)
        ? now
        : end.isBefore(firstDay)
        ? firstDay
        : end;
    final start = DateUtils.dateOnly(filter.customStartDate ?? firstDay);
    final startDate = start.isBefore(firstDay)
        ? firstDay
        : start.isAfter(endDate)
        ? endDate
        : start;

    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: isStart ? firstDay : startDate,
      lastDate: isStart ? endDate : now,
    );

    if (picked == null || !context.mounted) return;

    if (isStart && picked.isAfter(endDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Start date cannot be later than end date'),
        ),
      );
      return;
    }

    if (!isStart && picked.isBefore(startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date cannot be earlier than start date'),
        ),
      );
      return;
    }

    final newStart = isStart ? picked : startDate;
    final newEnd = isStart ? endDate : picked;
    ref.read(analyticsFilterProvider.notifier).setCustomRange(newStart, newEnd);
  }
}
