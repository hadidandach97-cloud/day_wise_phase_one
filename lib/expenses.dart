import 'package:flutter/material.dart';

import 'add_transaction.dart';
import 'transaction.dart';

class ExpensesPage extends StatefulWidget {
  const ExpensesPage({super.key});

  @override
  State<ExpensesPage> createState() => _ExpensesPageState();
}

class _ExpensesPageState extends State<ExpensesPage> {
  String selectedFilter = 'All';

  List<MoneyTransaction> filterTransactions() {
    List<MoneyTransaction> visible = [];
    for (MoneyTransaction transaction in transactions) {
      if (selectedFilter == 'All' ||
          (selectedFilter == 'Income' && transaction.type == 'Income') ||
          (selectedFilter == 'Expenses' && transaction.type == 'Expense')) {
        visible.add(transaction);
      }
    }
    return visible;
  }

  double getTotal(String currency, String type) {
    double total = 0;

    for (MoneyTransaction transaction in transactions) {
      if (transaction.currency == currency && transaction.type == type) {
        total += transaction.amount;
      }
    }

    return total;
  }

  String formatAmount(double amount) {
    return amount.toStringAsFixed(2);
  }

  String formatDate(DateTime date) {
    String month = date.month.toString().padLeft(2, '0');
    String day = date.day.toString().padLeft(2, '0');
    return '$month/$day/${date.year}';
  }

  Future<void> openTransactionForm({MoneyTransaction? transaction}) async {
    bool? transactionSaved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionPage(transaction: transaction),
      ),
    );

    if (transactionSaved == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    List<MoneyTransaction> shownTransactions = filterTransactions();
    List<String> filters = ['All', 'Income', 'Expenses'];
    List<Widget> filterChips = [];
    for (String filter in filters) {
      bool isSelected = selectedFilter == filter;
      Color labelColor = Colors.black87;
      if (isSelected) {
        labelColor = Colors.white;
      }
      filterChips.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: ChoiceChip(
            label: Text(filter, style: TextStyle(color: labelColor)),
            selected: isSelected,
            onSelected: (selected) {
              setState(() {
                selectedFilter = filter;
              });
            },
          ),
        ),
      );
    }

    double usdIncome = getTotal('USD', 'Income');
    double usdExpenses = getTotal('USD', 'Expense');
    double lbpIncome = getTotal('LBP', 'Income');
    double lbpExpenses = getTotal('LBP', 'Expense');

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 80),
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'USD Summary',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Total income: USD ${formatAmount(usdIncome)}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Total expenses: USD ${formatAmount(usdExpenses)}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Remaining balance: USD ${formatAmount(usdIncome - usdExpenses)}',
                  ),
                  const Divider(),
                  const Text(
                    'LBP Summary',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Total income: LBP ${formatAmount(lbpIncome)}',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Total expenses: LBP ${formatAmount(lbpExpenses)}',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Remaining balance: LBP ${formatAmount(lbpIncome - lbpExpenses)}',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: filterChips),
            ),
          ),
          if (shownTransactions.isEmpty)
            const Center(child: Text('No transactions in this section'))
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: shownTransactions.length,
              itemBuilder: (context, index) {
                MoneyTransaction transaction = shownTransactions[index];
                Color amountColor = transaction.type == 'Income'
                    ? Colors.green
                    : Colors.red;

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                transaction.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                '${transaction.currency} ${formatAmount(transaction.amount)}',
                                style: TextStyle(
                                  color: amountColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text('Category: ${transaction.category}'),
                              Text('Date: ${formatDate(transaction.date)}'),
                              if (transaction.note.isNotEmpty)
                                Text('Note: ${transaction.note}'),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        icon: const Icon(Icons.edit),
                        tooltip: 'Edit transaction',
                        onPressed: () {
                          openTransactionForm(transaction: transaction);
                        },
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 36,
                          minHeight: 36,
                        ),
                        icon: const Icon(Icons.delete),
                        tooltip: 'Delete transaction',
                        onPressed: () {
                          setState(() {
                            transactions.remove(transaction);
                          });
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openTransactionForm();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
