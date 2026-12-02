import 'package:flutter/material.dart';

import 'add_task.dart';
import 'add_transaction.dart';
import 'task.dart';
import 'transaction.dart';
import 'planner.dart';
import 'expenses.dart';
import 'reports.dart';
import 'profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  final List<String> pageTitles = [
    'Home',
    'Planner',
    'Expenses',
    'Reports',
    'Profile',
  ];

  final List<Widget> pages = [
    const SizedBox.shrink(),
    const PlannerPage(),
    const ExpensesPage(),
    const ReportsPage(),
    const ProfilePage(),
  ];

  String formatDate(DateTime date) {
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    return '$month/$day/${date.year}';
  }

  String formatAmount(double amount) {
    return amount.toStringAsFixed(2);
  }

  Future<void> openAddTaskPage() async {
    bool? taskWasSaved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddTaskPage()),
    );

    if (taskWasSaved == true && mounted) {
      setState(() {});
    }
  }

  Future<void> openAddTransactionPage() async {
    bool? transactionWasSaved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AddTransactionPage()),
    );

    if (transactionWasSaved == true && mounted) {
      setState(() {});
    }
  }

  Widget buildDashboard() {
    DateTime today = DateUtils.dateOnly(DateTime.now());
    List<Task> todayTasks = [];
    List<MoneyTransaction> recentTransactions = [];

    int completedTaskCount = 0;
    double todayUsdSpending = 0;
    double todayLbpSpending = 0;

    // Find today's tasks and count the completed ones.
    for (Task task in tasks) {
      if (DateUtils.isSameDay(task.date, today)) {
        todayTasks.add(task);

        if (task.completed) {
          completedTaskCount++;
        }
      }
    }

    // Count today's expenses separately for each currency.
    for (MoneyTransaction transaction in transactions) {
      if (DateUtils.isSameDay(transaction.date, today) &&
          transaction.type == 'Expense') {
        if (transaction.currency == 'USD') {
          todayUsdSpending += transaction.amount;
        } else if (transaction.currency == 'LBP') {
          todayLbpSpending += transaction.amount;
        }
      }

      recentTransactions.add(transaction);
    }

    // Sort the copy so the original transaction list stays in its current order.
    recentTransactions.sort((first, second) {
      return second.date.compareTo(first.date);
    });

    if (recentTransactions.length > 5) {
      recentTransactions = recentTransactions.sublist(0, 5);
    }

    double progress = 0;
    if (todayTasks.isNotEmpty) {
      progress = completedTaskCount / todayTasks.length;
    }

    String usdSpending = 'USD: ${formatAmount(todayUsdSpending)}';
    String lbpSpending = 'LBP: ${formatAmount(todayLbpSpending)}';
    String firstSpending = usdSpending;
    String secondSpending = lbpSpending;
    if (preferredCurrency == 'LBP') {
      firstSpending = lbpSpending;
      secondSpending = usdSpending;
    }

    List<Widget> dashboardItems = [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
        child: Text(
          'Welcome, $userName!',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
      Row(
        children: [
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Text('Tasks today'),
                    Text(
                      '${todayTasks.length}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Text('Completed'),
                    Text(
                      '$completedTaskCount',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Today\'s spending',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Text(firstSpending),
              Text(secondSpending),
            ],
          ),
        ),
      ),
      Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Task completion',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  color: const Color(0xFF6245AD),
                  backgroundColor: const Color(0xFFEDE7F8),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$completedTaskCount of ${todayTasks.length} tasks completed',
              ),
            ],
          ),
        ),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          'Today\'s Tasks',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    ];

    if (todayTasks.isEmpty) {
      dashboardItems.add(
        const Card(
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Text('No tasks scheduled for today'),
          ),
        ),
      );
    } else {
      for (Task task in todayTasks) {
        dashboardItems.add(
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Row(
              children: [
                Checkbox(
                  value: task.completed,
                  onChanged: (value) {
                    setState(() {
                      task.completed = value ?? false;
                    });
                  },
                ),
                Expanded(
                  child: Text(
                    task.title,
                    style: TextStyle(
                      color: task.completed ? Colors.green : Colors.black87,
                      decoration: task.completed
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    }

    dashboardItems.add(
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Text(
          'Recent Transactions',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );

    if (recentTransactions.isEmpty) {
      dashboardItems.add(
        const Card(
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Padding(
            padding: EdgeInsets.all(12),
            child: Text('No transactions yet'),
          ),
        ),
      );
    } else {
      for (MoneyTransaction transaction in recentTransactions) {
        Color amountColor = transaction.type == 'Income'
            ? Colors.green
            : Colors.red;
        String sign = transaction.type == 'Income' ? '+' : '-';

        dashboardItems.add(
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '${transaction.category} • ${formatDate(transaction.date)}',
                        ),
                      ],
                    ),
                  ),
                  Flexible(
                    child: Text(
                      '$sign ${transaction.currency} ${formatAmount(transaction.amount)}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.bold,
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

    dashboardItems.add(
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        child: Column(
          children: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: openAddTaskPage,
                icon: const Icon(Icons.add_task),
                label: const Text('Add Task'),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: openAddTransactionPage,
                icon: const Icon(Icons.add_card),
                label: const Text('Add Transaction'),
              ),
            ),
          ],
        ),
      ),
    );

    return ListView(children: dashboardItems);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(pageTitles[selectedIndex]), centerTitle: true),
      body: selectedIndex == 0 ? buildDashboard() : pages[selectedIndex],
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          onTap: (int index) {
            setState(() {
              selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Icon(Icons.event_note),
              label: 'Planner',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet),
              label: 'Expenses',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Reports',
            ),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    );
  }
}
