import 'dart:ui' as ui;

import 'package:expensetracker/core/utils/formatters.dart';
import 'package:expensetracker/features/wallet_currency/providers/wallet_provider.dart';
import 'package:expensetracker/models/budget_model.dart';
import 'package:expensetracker/models/category_model.dart';
import 'package:expensetracker/models/transaction_model.dart';
import 'package:expensetracker/models/wallet_model.dart';
import 'package:expensetracker/providers/auth_provider.dart';
import 'package:expensetracker/providers/budget_provider.dart';
import 'package:expensetracker/providers/category_provider.dart';
import 'package:expensetracker/providers/transaction_provider.dart';
import 'package:expensetracker/views/analytics/widgets/expense_pie_chart.dart';
import 'package:expensetracker/views/app_shell/app_shell_providers.dart';
import 'package:expensetracker/views/budgets/widgets/budget_progress_tile.dart';
import 'package:expensetracker/views/dashboard/widgets/dashboard_budget.dart';
import 'package:expensetracker/views/dashboard/widgets/recent_transactions_header.dart';
import 'package:expensetracker/widgets/financial_summary.dart';
import 'package:expensetracker/views/dashboard/widgets/recent_transactions_list.dart';
import 'package:expensetracker/views/transactions/widgets/transaction_form.dart';
import 'package:expensetracker/widgets/expensee_motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final _today = DateTime.now();
final _purchase = TransactionModel(
  id: 'one',
  title: 'Lunch',
  amount: 60,
  type: 'expense',
  categoryId: 'food',
  walletId: 'w',
  date: _today.toIso8601String(),
);
final _budget = BudgetModel(
  id: 'food_limit',
  categoryId: 'food',
  walletId: 'w',
  amount: 100,
  monthYear: Formatters.monthYear(_today),
);

class _Transactions extends Transactions {
  @override
  Future<List<TransactionModel>> build() async => [_purchase];

  @override
  Future<void> add(TransactionModel transaction) async {
    state = AsyncData([transaction, ...state.requireValue]);
  }
}

class _Categories extends Categories {
  @override
  Future<List<CategoryModel>> build() async => [
    const CategoryModel(
      id: 'food',
      name: 'Food',
      type: 'expense',
      icon: 'restaurant',
      color: '#ff5500',
    ),
  ];
}

class _Budgets extends Budgets {
  @override
  Future<List<BudgetModel>> build() async => [_budget];
}

class _Wallets extends Wallets {
  @override
  Future<List<WalletModel>> build() async => [
    const WalletModel(id: 'w', name: 'Personal', balance: 150),
    const WalletModel(id: 'other', name: 'Cash', balance: 40),
  ];
}

Future<ProviderContainer> _mount(WidgetTester tester, Widget child) async {
  final container = ProviderContainer(
    overrides: [
      transactionsProvider.overrideWith(_Transactions.new),
      budgetsProvider.overrideWith(_Budgets.new),
      categoriesProvider.overrideWith(_Categories.new),
      walletsProvider.overrideWith(_Wallets.new),
      currencySymbolProvider.overrideWith((ref) async => r'$'),
      currentUserIdProvider.overrideWith((ref) => 'user'),
    ],
  );
  addTearDown(container.dispose);
  await container.read(walletsProvider.future);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(home: Scaffold(body: child)),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Dashboard shows the same wallet balance as its label', () async {
    final container = ProviderContainer(
      overrides: [walletsProvider.overrideWith(_Wallets.new)],
    );
    addTearDown(container.dispose);
    container.listen(dashboardDisplayBalanceProvider, (_, _) {});
    expect(await container.read(dashboardDisplayBalanceProvider.future), 150);
    container.read(selectedWalletIdProvider.notifier).setSelectedId('other');
    expect(await container.read(dashboardDisplayBalanceProvider.future), 40);
    expect(container.read(activeWalletNameProvider), 'Cash');
  });

  test(
    'Each 3D scene has one finite animation and a single-frame still',
    () async {
      for (final scene in MoneyScene.values) {
        for (final motion in [false, true]) {
          final suffix = motion ? '-motion' : '';
          final bytes = await rootBundle.load(
            'assets/${scene.name}$suffix.webp',
          );
          final codec = await ui.instantiateImageCodec(
            bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
          );
          try {
            expect(codec.frameCount, motion ? 40 : 1);
            if (motion) expect(codec.repetitionCount, 0);
          } finally {
            codec.dispose();
          }
        }
      }
    },
  );

  testWidgets('Reduced motion and inactive tabs select the still artwork', (
    t,
  ) async {
    for (final reduced in [true, false]) {
      for (final enabled in [true, false]) {
        await t.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: TickerMode(
              enabled: enabled,
              child: const MoneyArt(MoneyScene.goal),
            ),
          ),
        );
        final asset = t.widget<Image>(find.byType(Image)).image as AssetImage;
        expect(
          asset.assetName,
          enabled && !reduced ? 'assets/goal-motion.webp' : 'assets/goal.webp',
        );
      }
    }
    await t.pumpWidget(const SizedBox.shrink());
  });

  test('Today does not include future-dated transactions', () {
    final tomorrow = DateTime(_today.year, _today.month, _today.day + 1);
    expect(
      filterRecentTransactions([
        _purchase,
        _purchase.copyWith(date: tomorrow.toIso8601String()),
      ], 'Today'),
      [_purchase],
    );
  });

  testWidgets('Going over budget keeps the percentage and bounds the bar', (
    t,
  ) async {
    await _mount(
      t,
      BudgetProgressTile(
        progress: BudgetProgress(
          budget: _budget,
          spent: 120,
          categoryName: 'Food',
        ),
      ),
    );
    expect(find.text('120%'), findsOneWidget);
    expect(find.text(r'$20 over'), findsOneWidget);
    expect(
      t
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      1,
    );
  });

  testWidgets(
    'The category shortcut keeps the amount and supplies a default title',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(420, 960);
      addTearDown(t.view.resetDevicePixelRatio);
      addTearDown(t.view.resetPhysicalSize);
      final container = await _mount(t, TransactionForm());
      await t.enterText(find.byType(TextFormField).first, '25');
      await t.tap(find.text('Food'));
      await t.pumpAndSettle();
      expect(find.textContaining(r'$15 left'), findsOneWidget);
      await t.ensureVisible(find.text('Save'));
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      final saved = container.read(transactionsProvider).requireValue.first;
      expect(saved.title, 'Food');
      expect(saved.amount, 25);
      expect(saved.categoryId, 'food');
    },
  );

  testWidgets('An edit replaces the old expense in the budget preview', (
    t,
  ) async {
    await _mount(t, TransactionForm(transaction: _purchase));
    await t.enterText(find.byType(TextFormField).first, '110');
    await t.pumpAndSettle();
    expect(find.textContaining(r'$10 over budget'), findsOneWidget);
  });

  testWidgets('Hiding the balance also hides its currency and cents', (
    t,
  ) async {
    for (final hidden in [false, true]) {
      await t.pumpWidget(
        MaterialApp(
          home: Material(
            child: MoneyHeading(symbol: 'Rs', amount: 1250.75, hidden: hidden),
          ),
        ),
      );
      final amount = find.descendant(
        of: find.byType(MoneyHeading),
        matching: find.byType(Text),
      );
      final label = t.widget<Text>(amount);
      expect(label.textSpan!.toPlainText(), hidden ? '••••••' : 'Rs 1,250.75');
      expect(label.semanticsLabel, hidden ? 'Amount hidden' : null);
    }
  });

  testWidgets('The category list and chart share a selection', (t) async {
    await _mount(t, const SingleChildScrollView(child: ExpensePieChart()));
    expect(find.text('Total spent'), findsOneWidget);
    await t.tap(find.text('Food'));
    await t.pumpAndSettle();
    expect(find.text('100.0%'), findsOneWidget);
    await t.tap(find.text('Food').last);
    await t.pumpAndSettle();
    expect(find.text('Total spent'), findsOneWidget);
  });

  testWidgets('Home opens activity and loads the target tab', (t) async {
    final c = await _mount(t, const RecentTransactionsHeader());
    c.listen(appShellNavigationIndexProvider, (_, _) {});
    c.listen(appShellVisitedIndexesProvider, (_, _) {});
    await t.tap(find.text('See all'));
    await t.pumpAndSettle();
    expect(c.read(appShellNavigationIndexProvider), 1);
    expect(c.read(appShellVisitedIndexesProvider), contains(1));
  });

  testWidgets(
    'Home names the over-budget category and leaves the percentage uncapped',
    (t) async {
      final c = await _mount(t, const DashboardBudget());
      await c
          .read(transactionsProvider.notifier)
          .add(_purchase.copyWith(id: 'two'));
      await t.pumpAndSettle();
      expect(find.text('Food over budget'), findsOneWidget);
      expect(find.text('120% used'), findsOneWidget);
    },
  );
}
