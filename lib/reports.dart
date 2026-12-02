import 'package:flutter/material.dart';

import 'profile.dart';
import 'task.dart';
import 'transaction.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String selectedCurrency = preferredCurrency;

  String formatAmount(double amount) {
    return amount.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    DateTime now = DateTime.now();
    int currentMonth = now.month;
    int currentYear = now.year;

    double monthlyIncome = 0;
    double monthlyExpenses = 0;

    List<String> categories = [];
    List<double> categoryAmounts = [];

    // One pass counts this month's money and groups expenses by category.
    for (MoneyTransaction transaction in transactions) {
      if (transaction.date.month == currentMonth &&
          transaction.date.year == currentYear &&
          transaction.currency == selectedCurrency) {
        if (transaction.type == 'Income') {
          monthlyIncome += transaction.amount;
        } else if (transaction.type == 'Expense') {
          monthlyExpenses += transaction.amount;
          int categoryIndex = categories.indexOf(transaction.category);
          if (categoryIndex == -1) {
            categories.add(transaction.category);
            categoryAmounts.add(transaction.amount);
          } else {
            categoryAmounts[categoryIndex] += transaction.amount;
          }
        }
      }
    }

    int completedTasks = 0;
    int pendingTasks = 0;

    for (Task task in tasks) {
      if (task.completed) {
        completedTasks++;
      } else {
        pendingTasks++;
      }
    }

    int totalTasks = tasks.length;
    double completionRate = 0;
    if (totalTasks > 0) {
      completionRate = completedTasks / totalTasks;
    }

    List<Widget> categoryRows = [];

    for (int i = 0; i < categories.length; i++) {
      double spendingPercent = 0;
      if (monthlyExpenses > 0) {
        spendingPercent = categoryAmounts[i] / monthlyExpenses;
      }

      categoryRows.add(
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(child: Text(categories[i])),
                  Flexible(
                    child: Text(
                      '$selectedCurrency ${formatAmount(categoryAmounts[i])}',
                      textAlign: TextAlign.end,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: spendingPercent,
                color: const Color(0xFF6245AD),
                backgroundColor: const Color(0xFFEDE7F8),
              ),
            ],
          ),
        ),
      );
    }

    if (categoryRows.isEmpty) {
      categoryRows.add(const Text('No spending recorded this month'));
    }

    String monthName = now.month.toString().padLeft(2, '0');

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Money Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text('Month: $monthName/${now.year}'),
                  DropdownButton<String>(
                    value: selectedCurrency,
                    iconSize: 20,
                    items: const [
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                      DropdownMenuItem(value: 'LBP', child: Text('LBP')),
                    ],
                    onChanged: (String? currency) {
                      if (currency != null) {
                        setState(() {
                          selectedCurrency = currency;
                        });
                      }
                    },
                  ),
                  Text(
                    'Monthly total income: $selectedCurrency ${formatAmount(monthlyIncome)}',
                    style: const TextStyle(color: Colors.green),
                  ),
                  Text(
                    'Monthly total expenses: $selectedCurrency ${formatAmount(monthlyExpenses)}',
                    style: const TextStyle(color: Colors.red),
                  ),
                  Text(
                    'Remaining balance: $selectedCurrency ${formatAmount(monthlyIncome - monthlyExpenses)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Task Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text('Total tasks: $totalTasks'),
                  Text('Completed tasks: $completedTasks'),
                  Text('Pending tasks: $pendingTasks'),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: completionRate,
                    color: const Color(0xFF6245AD),
                    backgroundColor: const Color(0xFFEDE7F8),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Task completion: ${(completionRate * 100).toStringAsFixed(1)}%',
                  ),
                ],
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Monthly Spending by Category',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: categoryRows,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
