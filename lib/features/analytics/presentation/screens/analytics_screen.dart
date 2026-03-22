import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/analytics_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AnalyticsProvider>();
    final categories = provider.expensesByCategory.entries.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Аналітика')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(
              child: ListTile(
                title: const Text('Баланс'),
                subtitle: Text(provider.balance.toStringAsFixed(2)),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Доходи'),
                subtitle: Text(provider.totalIncome.toStringAsFixed(2)),
              ),
            ),
            Card(
              child: ListTile(
                title: const Text('Витрати'),
                subtitle: Text(provider.totalExpense.toStringAsFixed(2)),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Витрати по категоріях',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: BarChart(
                BarChartData(
                  barGroups: List.generate(categories.length, (index) {
                    final item = categories[index];
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(toY: item.value),
                      ],
                    );
                  }),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ...categories.map(
              (e) => ListTile(
                title: Text(e.key),
                trailing: Text(e.value.toStringAsFixed(2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}