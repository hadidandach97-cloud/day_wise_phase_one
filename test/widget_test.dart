import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:day_wise_phase_one/add_task.dart';
import 'package:day_wise_phase_one/add_transaction.dart';
import 'package:day_wise_phase_one/expenses.dart';
import 'package:day_wise_phase_one/main.dart';
import 'package:day_wise_phase_one/planner.dart';
import 'package:day_wise_phase_one/profile.dart';
import 'package:day_wise_phase_one/reports.dart';
import 'package:day_wise_phase_one/task.dart';
import 'package:day_wise_phase_one/transaction.dart';

void main() {
  setUp(() {
    tasks.clear();
    transactions.clear();
    userName = 'Student';
    preferredCurrency = 'USD';
  });

  testWidgets('all five navigation pages open and profile updates home', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Welcome, Student!'), findsOneWidget);

    List<String> pageNames = ['Planner', 'Expenses', 'Reports', 'Profile'];

    for (String pageName in pageNames) {
      Finder navigationItem = find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(pageName),
      );

      await tester.tap(navigationItem);
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text(pageName)),
        findsOneWidget,
      );
    }

    await tester.enterText(find.byType(TextField), 'Alex');
    await tester.tap(find.text('Save Name'));
    await tester.pumpAndSettle();

    Finder homeItem = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text('Home'),
    );
    await tester.tap(homeItem);
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Alex!'), findsOneWidget);
  });

  testWidgets('a task can be added, completed, edited and deleted', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.scrollUntilVisible(
      find.text('Add Task'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    expect(find.byType(AddTaskPage), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Review Dart');
    await tester.ensureVisible(find.text('Save Task'));
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();

    Finder plannerItem = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text('Planner'),
    );
    await tester.tap(plannerItem);
    await tester.pumpAndSettle();

    expect(find.byType(PlannerPage), findsOneWidget);
    expect(find.text('Review Dart'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('No tasks in this section'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Review Dart'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Review Flutter');
    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();

    expect(find.text('Review Flutter'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete).first);
    await tester.pumpAndSettle();
    expect(find.text('No tasks in this section'), findsOneWidget);
  });

  testWidgets(
    'transactions can be added, edited and deleted without mixing currencies',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      Finder expensesItem = find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Expenses'),
      );
      await tester.tap(expensesItem);
      await tester.pumpAndSettle();

      expect(find.byType(ExpensesPage), findsOneWidget);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(AddTransactionPage), findsOneWidget);
      List<Finder> fields = [
        find.byType(TextField).at(0),
        find.byType(TextField).at(1),
      ];
      await tester.enterText(fields[0], 'Lunch');
      await tester.enterText(fields[1], '20.00');
      await tester.ensureVisible(find.text('Save Transaction'));
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();

      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Total expenses: USD 20.00'), findsOneWidget);
      expect(find.text('Total expenses: LBP 0.00'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.edit).first);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Part-time pay');
      await tester.enterText(find.byType(TextField).at(1), '75');

      await tester.tap(find.byType(DropdownButton<String>).at(0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Income').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(DropdownButton<String>).at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LBP').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();

      expect(find.text('Part-time pay'), findsOneWidget);
      expect(find.text('Total expenses: USD 0.00'), findsOneWidget);
      expect(find.text('Total income: LBP 75.00'), findsOneWidget);

      Finder reportsItem = find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Reports'),
      );
      await tester.tap(reportsItem);
      await tester.pumpAndSettle();
      expect(find.byType(ReportsPage), findsOneWidget);

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('LBP').last);
      await tester.pumpAndSettle();

      expect(find.text('Monthly total income: LBP 75.00'), findsOneWidget);

      await tester.tap(expensesItem);
      await tester.pumpAndSettle();
      Finder homeItem = find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text('Home'),
      );
      await tester.tap(homeItem);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Part-time pay'),
        250,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Part-time pay'), findsOneWidget);

      await tester.tap(expensesItem);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.delete).first);
      await tester.pumpAndSettle();
      expect(find.text('No transactions in this section'), findsOneWidget);
    },
  );

  testWidgets('an empty task title shows a validation message', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    await tester.scrollUntilVisible(
      find.text('Add Task'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add Task'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Task'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a task title'), findsOneWidget);
  });

  testWidgets('empty transaction name and invalid amount are rejected', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    Finder expensesItem = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text('Expenses'),
    );
    await tester.tap(expensesItem);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save Transaction'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a transaction name'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Bus');
    await tester.enterText(find.byType(TextField).at(1), '0');
    await tester.tap(find.text('Save Transaction'));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(
      find.text('Please enter an amount greater than zero'),
      findsOneWidget,
    );
  });

  testWidgets('main pages fit a narrow phone layout without overflow', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    List<String> pageNames = [
      'Planner',
      'Expenses',
      'Reports',
      'Profile',
      'Home',
    ];

    for (String pageName in pageNames) {
      Finder navigationItem = find.descendant(
        of: find.byType(BottomNavigationBar),
        matching: find.text(pageName),
      );

      await tester.tap(navigationItem);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Overflow on $pageName');
    }
  });

  testWidgets(
    'planner shows future and overdue tasks and can reopen a done task',
    (tester) async {
      DateTime now = DateTime.now();
      tasks.add(
        Task(
          title: 'Future task',
          date: now.add(const Duration(days: 2)),
          priority: 'Low',
          completed: false,
        ),
      );
      tasks.add(
        Task(
          title: 'Past task',
          date: now.subtract(const Duration(days: 2)),
          priority: 'High',
          completed: false,
        ),
      );
      await tester.pumpWidget(const MyApp());
      await openTab(tester, 'Planner');
      await tester.tap(find.text('Upcoming'));
      await tester.pumpAndSettle();
      expect(find.text('Future task'), findsOneWidget);
      await tester.ensureVisible(find.text('Overdue'));
      await tester.tap(find.text('Overdue'));
      await tester.pumpAndSettle();
      expect(find.text('Past task'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('Past task'), findsOneWidget);
      await tester.tap(find.byType(Checkbox));
      await tester.pumpAndSettle();
      expect(tasks.last.completed, isFalse);
    },
  );

  testWidgets('currency preference defaults reports and new entries', (
    tester,
  ) async {
    DateTime today = DateTime.now();
    transactions.add(
      MoneyTransaction(
        name: 'Bus',
        amount: 20,
        type: 'Expense',
        category: 'Transport',
        currency: 'LBP',
        date: today,
        note: 'Ticket',
      ),
    );
    transactions.add(
      MoneyTransaction(
        name: 'Pay',
        amount: 100,
        type: 'Income',
        category: 'Salary',
        currency: 'LBP',
        date: today,
        note: '',
      ),
    );
    transactions.add(
      MoneyTransaction(
        name: 'Old bus',
        amount: 200,
        type: 'Expense',
        category: 'Transport',
        currency: 'LBP',
        date: DateTime(today.year - 1, today.month, 1),
        note: '',
      ),
    );
    transactions.add(
      MoneyTransaction(
        name: 'Snack',
        amount: 5,
        type: 'Expense',
        category: 'Food',
        currency: 'USD',
        date: today,
        note: '',
      ),
    );
    await tester.pumpWidget(const MyApp());
    await openTab(tester, 'Profile');
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('LBP').last);
    await tester.pumpAndSettle();

    await openTab(tester, 'Reports');
    expect(find.text('Monthly total income: LBP 100.00'), findsOneWidget);
    expect(find.text('Monthly total expenses: LBP 20.00'), findsOneWidget);
    expect(find.text('Remaining balance: LBP 80.00'), findsOneWidget);
    expect(find.text('Transport'), findsOneWidget);

    await openTab(tester, 'Home');
    expect(find.text('LBP: 20.00'), findsOneWidget);
    expect(find.text('USD: 5.00'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('LBP: 20.00')).dy,
      lessThan(tester.getTopLeft(find.text('USD: 5.00')).dy),
    );

    await openTab(tester, 'Expenses');
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.text('Pay'), findsOneWidget);
    expect(find.text('Bus'), findsNothing);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<DropdownButton<String>>(
            find.byType(DropdownButton<String>).at(1),
          )
          .value,
      'LBP',
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(transactions.length, 4);
  });

  testWidgets('invalid numbers leave the transaction form open', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await openTab(tester, 'Expenses');
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Lunch');
    for (String amount in ['', 'abc', '-1', 'NaN', 'Infinity']) {
      await tester.enterText(find.byType(TextField).at(1), amount);
      await tester.ensureVisible(find.text('Save Transaction'));
      await tester.tap(find.text('Save Transaction'));
      await tester.pumpAndSettle();
      expect(find.byType(AddTransactionPage), findsOneWidget);
      expect(transactions, isEmpty);
    }
  });

  testWidgets('forms scroll to their save buttons with a keyboard inset', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpWidget(const MyApp());

    for (String tab in ['Planner', 'Expenses']) {
      await openTab(tester, tab);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      await tester.showKeyboard(find.byType(TextField).first);
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      await tester.pumpAndSettle();
      String saveLabel = tab == 'Planner' ? 'Save Task' : 'Save Transaction';
      await tester.ensureVisible(find.text(saveLabel));
      await tester.pumpAndSettle();
      expect(find.text(saveLabel).hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
    }
  });
}

Future<void> openTab(WidgetTester tester, String name) async {
  await tester.tap(
    find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text(name),
    ),
  );
  await tester.pumpAndSettle();
}
