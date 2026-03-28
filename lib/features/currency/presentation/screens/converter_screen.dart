import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/currency_provider.dart';

class ConverterScreen extends StatefulWidget {
  const ConverterScreen({super.key});

  @override
  State<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends State<ConverterScreen> {
  final _amountController = TextEditingController(text: '100');
  final _currencies = const ['USD', 'EUR', 'UAH', 'GBP', 'PLN'];
  final _results = <String, double>{};

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CurrencyProvider>().loadRates());
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _convert() {
    final provider = context.read<CurrencyProvider>();
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    setState(() {
      _results
        ..clear()
        ..addEntries(
          _currencies.map(
            (currency) => MapEntry(
              currency,
              provider.convert(amount: amount, targetCurrency: currency),
            ),
          ),
        );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrencyProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                TextFormField(
                  controller: _amountController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Сума в USD',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: provider.isLoading ? null : _convert,
                    child: const Text('Конвертувати'),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (provider.isLoading)
          const Center(child: CircularProgressIndicator())
        else if (provider.errorMessage != null)
          Center(child: Text(provider.errorMessage!))
        else if (_results.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: _results.entries
                    .map(
                      (entry) => ListTile(
                        title: Text(entry.key),
                        trailing: Text(entry.value.toStringAsFixed(2)),
                      ),
                    )
                    .toList(),
              ),
            ),
          )
        else
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Введи суму та натисни "Конвертувати"'),
            ),
          ),
      ],
    );
  }
}
