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

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<CurrencyProvider>().loadRates();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CurrencyProvider>();
    final amount = double.tryParse(_amountController.text) ?? 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Конвертер валют')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: provider.isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Сума в USD'),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 20),
                  Text('EUR: ${provider.convert(amount, 'EUR').toStringAsFixed(2)}'),
                  Text('UAH: ${provider.convert(amount, 'UAH').toStringAsFixed(2)}'),
                  Text('PLN: ${provider.convert(amount, 'PLN').toStringAsFixed(2)}'),
                  Text('GBP: ${provider.convert(amount, 'GBP').toStringAsFixed(2)}'),
                ],
              ),
      ),
    );
  }
}