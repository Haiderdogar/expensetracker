import 'package:expensetracker/core/database/database_helper.dart';
import 'package:expensetracker/core/router/app_router.dart';
import 'package:expensetracker/core/security/secure_storage_service.dart';
import 'package:expensetracker/core/theme/app_theme.dart';
import 'package:expensetracker/core/utils/app_currency_picker.dart';
import 'package:expensetracker/core/utils/category_utils.dart';
import 'package:expensetracker/core/utils/global_keys.dart';
import 'package:expensetracker/features/app_lock/screens/auth_screen.dart';
import 'package:expensetracker/features/wallet_currency/providers/wallet_provider.dart';
import 'package:expensetracker/models/budget_model.dart';
import 'package:expensetracker/models/category_model.dart';
import 'package:expensetracker/models/note_model.dart';
import 'package:expensetracker/models/transaction_model.dart';
import 'package:expensetracker/models/wallet_model.dart';
import 'package:expensetracker/providers/auth_provider.dart';
import 'package:expensetracker/providers/budget_provider.dart';
import 'package:expensetracker/providers/category_provider.dart';
import 'package:expensetracker/providers/database_provider.dart';
import 'package:expensetracker/providers/note_provider.dart';
import 'package:expensetracker/providers/transaction_provider.dart';
import 'package:expensetracker/views/app_shell/app_shell_logout_button.dart';
import 'package:expensetracker/views/budgets/budgets_screen.dart';
import 'package:expensetracker/views/budgets/budgets_ui_providers.dart';
import 'package:expensetracker/views/categories/category_management_screen.dart';
import 'package:expensetracker/views/notes/note_editor_screen.dart';
import 'package:expensetracker/views/profile/profile_draft_provider.dart';
import 'package:expensetracker/views/profile/widgets/profile_body.dart';
import 'package:expensetracker/views/settings/widgets/settings_account_section.dart';
import 'package:expensetracker/views/settings/widgets/settings_security_section.dart';
import 'package:expensetracker/views/transactions/widgets/transaction_filter.dart';
import 'package:expensetracker/views/transactions/widgets/transaction_list.dart';
import 'package:expensetracker/widgets/app_surfaces.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Database extends Fake implements DatabaseHelper {
  final saved = <String, String>{};
  @override
  Future<void> setSetting(String key, String value) async {
    saved[key] = value;
  }
}

class _Profile extends ProfileDraftNotifier {
  @override
  ProfileDraft build() => const ProfileDraft(
    isLoading: false,
    isInitialized: true,
    isGoogleAccount: true,
    email: 'sam@example.com',
    savedEmail: 'sam@example.com',
    name: 'Sam',
    savedName: 'Sam',
  );
}

class _Auth extends AuthController {
  int signOuts = 0;
  @override
  Future<AuthStatus> build() async => AuthStatus.authenticated;
  @override
  Future<bool> verifyPin(String pin) async => pin == '1245';
  @override
  Future<void> signOut() async {
    signOuts++;
  }
}

class _Storage extends Fake implements SecureStorageService {
  final biometric = {'a': true, 'b': true};
  @override
  Future<bool> hasConfiguredPinLock([String? userId]) async => true;
  @override
  Future<bool> hasConfiguredBiometricLock([String? userId]) async =>
      biometric[userId] ?? false;
  @override
  Future<void> setBiometricEnabled(bool enabled, [String? userId]) async {
    biometric[userId!] = enabled;
  }
}

class _FailingNotes extends Notes {
  @override
  Future<List<NoteModel>> build() async => [];
  @override
  Future<void> save({
    String? id,
    required String title,
    required String content,
  }) async {
    throw StateError('Write failed');
  }
}

class _Categories extends Categories {
  @override
  Future<List<CategoryModel>> build() async => const [
    CategoryModel(
      id: 'food',
      name: 'Food',
      icon: 'restaurant',
      type: 'expense',
      color: '#FF6840',
    ),
    CategoryModel(
      id: 'fuel',
      name: 'Fuel',
      icon: 'directions_car',
      type: 'expense',
      color: 'broken',
    ),
    CategoryModel(
      id: 'salary',
      name: 'Salary',
      icon: 'work',
      type: 'income',
      color: '#00775B',
    ),
  ];
}

class _WritableCategories extends _Categories {
  _WritableCategories(this.fail);
  final bool fail;
  @override
  Future<CategoryModel> create({
    required String name,
    required String type,
    required String icon,
    required String color,
  }) async {
    if (fail) throw StateError('Write failed');
    final item = CategoryModel(
      id: 'side',
      name: name,
      type: type,
      icon: icon,
      color: color,
    );
    state = AsyncData([item, ...?state.value]);
    return item;
  }
}

class _Wallets extends Wallets {
  @override
  Future<List<WalletModel>> build() async => [
    const WalletModel(id: 'w', name: 'Personal', balance: 25),
  ];
}

class _Transactions extends Transactions {
  _Transactions({this.fail = false});
  final bool fail;
  static const row = TransactionModel(
    id: 'abc',
    userId: 'a',
    walletId: 'w',
    categoryId: 'food',
    title: 'Lunch',
    amount: 25,
    date: '2026-01-01',
    type: 'expense',
  );
  @override
  Future<List<TransactionModel>> build() async => [row];
  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 60));
    if (fail) throw StateError('Storage failure');
    state = const AsyncData([]);
  }

  @override
  Future<void> add(TransactionModel transaction) async {
    state = AsyncData([transaction]);
  }
}

Future<void> tapText(WidgetTester t, String text) async {
  await t.tap(find.text(text).last);
  await t.pumpAndSettle();
}

class _Budgets extends Budgets {
  @override
  Future<List<BudgetModel>> build() async => const [
    BudgetModel(
      id: 'limit',
      categoryId: 'food',
      amount: 100,
      monthYear: '2026-01',
    ),
  ];
}

class _LegacyTransactions extends Transactions {
  @override
  Future<List<TransactionModel>> build() async => [
    _Transactions.row,
    _Transactions.row.copyWith(
      id: 'legacy',
      date: 'invalid',
      title: 'Undated item',
    ),
    _Transactions.row.copyWith(id: 'other', date: '2025-12-01'),
    _Transactions.row.copyWith(id: 'deposit', type: 'income'),
  ];
}

void main() {
  for (final fail in [true, false]) {
    testWidgets(
      fail
          ? 'category creation reports a failed write'
          : 'new income category is visible even after an expense search',
      (t) async {
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              categoriesProvider.overrideWith(() => _WritableCategories(fail)),
              transactionsProvider.overrideWith(_Transactions.new),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: const CategoryManagementScreen(),
            ),
          ),
        );
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), 'Fo');
        await t.pumpAndSettle();
        await tapText(t, 'Add');
        await tapText(t, 'Income category');
        await t.enterText(find.byType(TextFormField), 'Freelance');
        await tapText(t, 'Create');
        expect(t.takeException(), isNull);
        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('Freelance'), fail ? findsNothing : findsOneWidget);
        expect(find.text('Food'), fail ? findsOneWidget : findsNothing);
      },
    );
  }

  test('invalid legacy dates cannot break the budget totals', () async {
    final container = ProviderContainer(
      overrides: [
        budgetsProvider.overrideWith(_Budgets.new),
        transactionsProvider.overrideWith(_LegacyTransactions.new),
        categoriesProvider.overrideWith(_Categories.new),
      ],
    );
    addTearDown(container.dispose);
    final totals = await container.read(
      monthBudgetProgressProvider(DateTime(2026, 1)).future,
    );
    expect(totals.single.spent, 25);
  });
  testWidgets(
    'budget editor retains the keyboard and value on a small screen',
    (t) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(320, 568);
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetViewInsets);
      addTearDown(t.view.resetDevicePixelRatio);
      final month = DateTime(2026, 1);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            categoriesProvider.overrideWith(_Categories.new),
            selectedBudgetMonthProvider.overrideWithValue(month),
            monthBudgetProgressProvider(month).overrideWith((_) async => []),
            currencySymbolProvider.overrideWith((_) async => 'Rs'),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            home: Builder(
              builder: (ctx) => Scaffold(
                body: TextButton(
                  onPressed: () => BudgetsScreen.showAddBudget(ctx),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tapText(t, 'Open');
      await tapText(t, 'Food');
      await t.enterText(find.byType(TextFormField), '235');
      await t.pump();
      t.view.viewInsets = const FakeViewPadding(bottom: 270);
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(
        t.widget<EditableText>(find.byType(EditableText)).focusNode.hasFocus,
        isTrue,
      );
      expect(find.text('235'), findsOneWidget);
      expect(t.getBottomLeft(find.text('Save')).dy, lessThan(298));
      await t.enterText(find.byType(TextFormField), 'NaN');
      await t.pumpAndSettle();
      expect(
        t.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
    },
  );

  test('editing the amount applies one net change to the original wallet', () {
    const lunch = _Transactions.row;
    expect(transactionBalanceDelta(lunch, lunch.copyWith(title: 'Meal')), 0);
    expect(transactionBalanceDelta(lunch, lunch.copyWith(amount: 15)), 10);
    expect(transactionBalanceDelta(lunch, lunch.copyWith(amount: 40)), -15);
    final income = lunch.copyWith(type: 'income');
    expect(transactionBalanceDelta(income, income.copyWith(amount: 30)), 5);
  });

  testWidgets(
    'profile cancel restores the draft and save retains Google account status',
    (t) async {
      final db = _Database();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            profileDraftProvider.overrideWith(_Profile.new),
            databaseHelperProvider.overrideWith((_) => db),
            currentUserIdProvider.overrideWith((_) => 'a'),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: const Scaffold(body: ProfileBody()),
          ),
        ),
      );
      await tapText(t, 'Edit profile');
      await t.enterText(find.byType(TextFormField), 'Discarded');
      await t.pump();
      await tapText(t, 'Cancel');
      expect(db.saved, isEmpty);
      await tapText(t, 'Edit profile');
      await t.enterText(find.byType(TextFormField), '  Sam Ali  ');
      await t.pump();
      await tapText(t, 'Save changes');
      expect(db.saved, {'profile_name_a': 'Sam Ali'});
      expect(find.text('Google account'), findsOneWidget);
      expect(find.text('Connect Google account'), findsNothing);
      expect(find.text('sam@example.com'), findsOneWidget);
      expect(find.text('Sam Ali'), findsWidgets);
    },
  );
  testWidgets('biometric switch updates only the signed in account', (t) async {
    final storage = _Storage();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWith((_) => 'a'),
          secureStorageProvider.overrideWith((_) => storage),
        ],
        child: const MaterialApp(home: Scaffold(body: SettingsBiometricTile())),
      ),
    );
    await t.pumpAndSettle();
    expect(t.widget<Switch>(find.byType(Switch)).value, isTrue);
    await t.tap(find.byType(Switch));
    await t.pumpAndSettle();
    expect(storage.biometric, {'a': false, 'b': true});
    expect(t.widget<Switch>(find.byType(Switch)).value, isFalse);
  });
  testWidgets(
    'resume lock blocks Back and keeps the editor draft until successful verification',
    (t) async {
      final navigator = GlobalKey<NavigatorState>();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_Auth.new),
            biometricEnabledProvider.overrideWith((_) async => false),
          ],
          child: MaterialApp(
            navigatorKey: navigator,
            home: const NoteEditorScreen(),
          ),
        ),
      );
      await t.enterText(find.byType(TextFormField).first, 'Private draft');
      await t.pump();
      final result = showResumeLock(navigator.currentState!);
      await t.pumpAndSettle();
      expect(find.text('Private draft'), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Enter your PIN'), findsOneWidget);
      for (final digit in '1234'.split('')) {
        await tapText(t, digit);
      }
      expect(find.text('Private draft'), findsNothing);
      for (final digit in '1245'.split('')) {
        await tapText(t, digit);
      }
      expect(await result, isTrue);
      expect(find.text('Private draft'), findsOneWidget);
    },
  );
  testWidgets('PIN setup requires an identical second entry', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [biometricEnabledProvider.overrideWith((_) async => false)],
        child: const MaterialApp(home: AuthScreen(isSetup: true)),
      ),
    );
    for (final digit in '1234'.split('')) {
      await tapText(t, digit);
    }
    expect(find.text('Confirm your PIN'), findsOneWidget);
    for (final digit in '1235'.split('')) {
      await tapText(t, digit);
    }
    expect(find.text('Create a PIN'), findsOneWidget);
    expect(find.text('PINs do not match'), findsOneWidget);
  });
  testWidgets(
    'drawer logout survives drawer disposal, respects cancellation and returns to bootstrap',
    (t) async {
      final auth = _Auth();
      final storage = _Storage()..biometric['a'] = false;
      final router = GoRouter(
        initialLocation: AppRoutes.shell,
        routes: [
          GoRoute(
            path: AppRoutes.bootstrap,
            builder: (_, _) => const Scaffold(body: Text('Signed out')),
          ),
          GoRoute(
            path: AppRoutes.shell,
            builder: (_, _) => Scaffold(
              key: appShellScaffoldKey,
              drawer: const Drawer(child: AppShellLogoutButton()),
              body: const Text('Signed in'),
            ),
          ),
          GoRoute(
            path: AppRoutes.logoutVerify,
            builder: (ctx, _) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('Stop'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Verified'),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => auth),
            currentUserIdProvider.overrideWith((_) => 'a'),
            secureStorageProvider.overrideWith((_) => storage),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      for (final cancel in [true, false]) {
        appShellScaffoldKey.currentState!.openDrawer();
        await t.pumpAndSettle();
        await tapText(t, 'Log out');
        await tapText(t, 'Log out');
        expect(find.byType(AppShellLogoutButton), findsNothing);
        await tapText(t, cancel ? 'Stop' : 'Verified');
        expect(auth.signOuts, cancel ? 0 : 1);
        expect(find.text(cancel ? 'Signed in' : 'Signed out'), findsOneWidget);
      }
    },
  );
  testWidgets(
    'account deletion requires the typed confirmation and can be cancelled',
    (t) async {
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(body: SettingsAccountSection()),
          ),
        ),
      );
      await tapText(t, 'Delete account');
      await tapText(t, 'Continue');
      final button = find.widgetWithText(FilledButton, 'Delete forever');
      expect(t.widget<FilledButton>(button).onPressed, isNull);
      await t.enterText(find.byType(TextField), 'DEL');
      await t.pump();
      expect(t.widget<FilledButton>(button).onPressed, isNull);
      await t.enterText(find.byType(TextField), 'DELETE');
      await t.pump();
      expect(t.widget<FilledButton>(button).onPressed, isNotNull);
      await tapText(t, 'Cancel');
      expect(find.byType(AlertDialog), findsNothing);
    },
  );
  testWidgets(
    'note write failure retains text and back offers discard or continue',
    (t) async {
      await t.pumpWidget(
        ProviderScope(
          overrides: [notesProvider.overrideWith(_FailingNotes.new)],
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<String>(
                      builder: (_) => const NoteEditorScreen(),
                    ),
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tapText(t, 'Open');
      await t.enterText(find.byType(TextFormField).first, 'Payments');
      await t.enterText(find.byType(TextFormField).last, 'Rent due');
      await t.pump();
      await tapText(t, 'Save note');
      expect(find.textContaining('Couldn’t save'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tapText(t, 'Cancel');
      expect(find.text('Rent due'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await tapText(t, 'Discard');
      expect(find.text('Open'), findsOneWidget);
    },
  );
  testWidgets(
    'currency search matches codes and names and returns exactly one selection',
    (t) async {
      final codes = <String>[];
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showAppCurrencyPicker(
                  context: ctx,
                  selectedCode: 'USD',
                  onSelect: (c) => codes.add(c.code),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tapText(t, 'Open');
      await t.enterText(find.byType(TextField), 'notacurrency');
      await t.pumpAndSettle();
      expect(find.text('No matching currencies'), findsOneWidget);
      await t.tap(find.byTooltip('Clear search'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'pkr');
      await t.pumpAndSettle();
      await tapText(t, 'PKR');
      expect(codes, ['PKR']);
    },
  );
  testWidgets('a blank category cannot be saved and a valid name is trimmed', (
    t,
  ) async {
    String? result;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => TextButton(
              onPressed: () async {
                result = await showNamePrompt(ctx, title: 'New category');
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tapText(t, 'Open');
    await tapText(t, 'Create');
    expect(find.text('Enter a name'), findsOneWidget);
    await t.enterText(find.byType(TextFormField), '  Train  ');
    await tapText(t, 'Create');
    expect(result, 'Train');
  });
  test('a malformed category color uses a readable fallback', () {
    expect(categoryColorFromHex('broken'), const Color(0xff56726a));
    expect(categoryColorFromHex('#008866'), const Color(0xff008866));
  });
  testWidgets(
    'category filtering only commits on apply and clear removes filters',
    (t) async {
      List<String>? selected = ['food'];
      await t.pumpWidget(
        ProviderScope(
          overrides: [categoriesProvider.overrideWith(_Categories.new)],
          child: MaterialApp(
            home: Scaffold(
              body: Consumer(
                builder: (ctx, ref, _) => TextButton(
                  onPressed: () => showUnifiedCategoryFilterSheet(
                    context: ctx,

                    selectedCategories: selected,
                    onSelected: (value) => selected = value,
                  ),
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tapText(t, 'Open');
      await tapText(t, 'Fuel');
      await t.tap(find.byTooltip('Close'));
      await t.pumpAndSettle();
      expect(selected, ['food']);
      await tapText(t, 'Open');
      await tapText(t, 'Fuel');
      await tapText(t, 'Apply (2)');
      expect(selected, ['food', 'fuel']);
      await tapText(t, 'Open');
      await tapText(t, 'Clear');
      await tapText(t, 'Apply');
      expect(selected, isNull);
    },
  );
  for (final fail in [true, false]) {
    testWidgets(
      fail
          ? 'swipe delete keeps a transaction after a failed write'
          : 'Undo restores the only transaction in a day',
      (t) async {
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserIdProvider.overrideWith((_) => 'a'),
              categoriesProvider.overrideWith(_Categories.new),
              walletsProvider.overrideWith(_Wallets.new),
              transactionsProvider.overrideWith(
                () => _Transactions(fail: fail),
              ),
              currencySymbolProvider.overrideWith((_) async => 'Rs'),
            ],
            child: const MaterialApp(home: Scaffold(body: TransactionList())),
          ),
        );
        await t.pumpAndSettle();
        await t.drag(find.byType(Dismissible), const Offset(-640, 0));
        await t.pumpAndSettle();
        await tapText(t, 'Delete');
        expect(t.takeException(), isNull);
        if (fail) {
          expect(find.text('Failed to delete transaction'), findsOneWidget);
        } else {
          expect(find.text('Lunch'), findsNothing);
          await tapText(t, 'Undo');
        }
        expect(find.text('Lunch'), findsOneWidget);
      },
    );
  }
}
