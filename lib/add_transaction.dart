import 'package:flutter/material.dart';

import 'transaction.dart';
import 'profile.dart';

class AddTransactionPage extends StatefulWidget {
  final MoneyTransaction? transaction;

  const AddTransactionPage({super.key, this.transaction});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  final List<String> categories = [
    'Food',
    'Transport',
    'Shopping',
    'Education',
    'Salary',
    'Other',
  ];

  String selectedType = 'Expense';
  String selectedCurrency = preferredCurrency;
  String selectedCategory = 'Food';
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();

    MoneyTransaction? transaction = widget.transaction;
    if (transaction != null) {
      nameController.text = transaction.name;
      amountController.text = transaction.amount.toString();
      noteController.text = transaction.note;
      selectedType = transaction.type;
      selectedCurrency = transaction.currency;
      selectedCategory = 'Other';
      if (categories.contains(transaction.category)) {
        selectedCategory = transaction.category;
      }
      selectedDate = transaction.date;
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> chooseDate() async {
    DateTime? date = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (date != null && mounted) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  void saveTransaction() {
    String name = nameController.text.trim();
    double? amount = double.tryParse(amountController.text.trim());

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a transaction name')),
      );
      return;
    }

    if (amount == null || !amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter an amount greater than zero'),
        ),
      );
      return;
    }

    MoneyTransaction? transaction = widget.transaction;
    if (transaction == null) {
      transactions.add(
        MoneyTransaction(
          name: name,
          amount: amount,
          type: selectedType,
          category: selectedCategory,
          currency: selectedCurrency,
          date: selectedDate,
          note: noteController.text.trim(),
        ),
      );
    } else {
      transaction.name = name;
      transaction.amount = amount;
      transaction.type = selectedType;
      transaction.category = selectedCategory;
      transaction.currency = selectedCurrency;
      transaction.date = selectedDate;
      transaction.note = noteController.text.trim();
    }

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    String dateText =
        '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}';

    List<DropdownMenuItem<String>> categoryItems = [];
    for (String category in categories) {
      categoryItems.add(
        DropdownMenuItem(value: category, child: Text(category)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.transaction == null ? 'Add Transaction' : 'Edit Transaction',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Transaction name',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButton<String>(
              value: selectedType,
              iconSize: 20,
              items: const [
                DropdownMenuItem(value: 'Income', child: Text('Income')),
                DropdownMenuItem(value: 'Expense', child: Text('Expense')),
              ],
              onChanged: (String? type) {
                if (type != null) {
                  setState(() {
                    selectedType = type;
                  });
                }
              },
            ),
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
            DropdownButton<String>(
              value: selectedCategory,
              iconSize: 20,
              items: categoryItems,
              onChanged: (String? category) {
                if (category != null) {
                  setState(() {
                    selectedCategory = category;
                  });
                }
              },
            ),
            Row(
              children: [
                Expanded(child: Text('Date: $dateText')),
                TextButton(
                  onPressed: chooseDate,
                  child: const Text('Choose date'),
                ),
              ],
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveTransaction,
                child: const Text('Save Transaction'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
