import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/currency/presentation/screens/converter_screen.dart';
import '../../features/transactions/presentation/screens/transactions_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final _screens = const [
    TransactionsScreen(),
    AnalyticsScreen(),
    ConverterScreen(),
  ];

  final _titles = const [
    'Транзакції',
    'Аналітика',
    'Конвертер',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_currentIndex]),
        actions: [
          IconButton(
            onPressed: () async {
              await context.read<AuthProvider>().logout();
            },
            icon: const Icon(Icons.logout),
            tooltip: 'Вийти',
          ),
        ],
      ),
      body: _screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'Транзакції',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart),
            label: 'Аналітика',
          ),
          NavigationDestination(
            icon: Icon(Icons.currency_exchange),
            label: 'Конвертер',
          ),
        ],
      ),
    );
  }
}
