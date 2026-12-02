class MoneyTransaction {
  String name;
  double amount;
  String type;
  String category;
  String currency;
  DateTime date;
  String note;

  MoneyTransaction({
    required this.name,
    required this.amount,
    required this.type,
    required this.category,
    required this.currency,
    required this.date,
    required this.note,
  });
}

// Sample transactions are stored in memory while the app is running.
List<MoneyTransaction> transactions = [
  MoneyTransaction(
    name: 'Coffee',
    amount: 4.50,
    type: 'Expense',
    category: 'Food',
    currency: 'USD',
    date: DateTime(2026, 12, 1),
    note: 'Coffee between classes',
  ),
  MoneyTransaction(
    name: 'Transport',
    amount: 150000,
    type: 'Expense',
    category: 'Transport',
    currency: 'LBP',
    date: DateTime(2026, 12, 1),
    note: 'Bus fare',
  ),
  MoneyTransaction(
    name: 'Groceries',
    amount: 32.75,
    type: 'Expense',
    category: 'Shopping',
    currency: 'USD',
    date: DateTime(2026, 11, 30),
    note: 'Weekly shopping',
  ),
  MoneyTransaction(
    name: 'Salary',
    amount: 500,
    type: 'Income',
    category: 'Salary',
    currency: 'USD',
    date: DateTime(2026, 11, 28),
    note: 'Part-time work',
  ),
  MoneyTransaction(
    name: 'Salary',
    amount: 50000000,
    type: 'Income',
    category: 'Salary',
    currency: 'LBP',
    date: DateTime(2026, 11, 28),
    note: 'Part-time work',
  ),
];
