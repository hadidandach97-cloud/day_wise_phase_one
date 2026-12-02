import 'package:flutter/material.dart';

String userName = 'Student';
String preferredCurrency = 'USD';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final TextEditingController nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    nameController.text = userName;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void saveName() {
    String newName = nameController.text.trim();

    if (newName.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please enter a name')));
      return;
    }

    setState(() {
      userName = newName;
    });

    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Name updated')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 12),
          const Center(
            child: CircleAvatar(
              radius: 48,
              backgroundColor: Color(0xFF6245AD),
              child: Icon(Icons.person, size: 54, color: Colors.white),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              userName,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'User name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: saveName, child: const Text('Save Name')),
          const SizedBox(height: 20),
          const Row(
            children: [
              Icon(Icons.currency_exchange, color: Color(0xFF6245AD)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Preferred currency',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          DropdownButton<String>(
            value: preferredCurrency,
            isExpanded: true,
            items: const [
              DropdownMenuItem(value: 'USD', child: Text('USD')),
              DropdownMenuItem(value: 'LBP', child: Text('LBP')),
            ],
            onChanged: (String? currency) {
              if (currency != null) {
                setState(() {
                  preferredCurrency = currency;
                });
              }
            },
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'About DayWise',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Application name: DayWise'),
                  Text('Application version: 1.0'),
                  SizedBox(height: 8),
                  Text(
                    'DayWise helps you organize daily tasks and keep track of '
                    'personal expenses.',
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
