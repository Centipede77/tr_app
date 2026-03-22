import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../shared/widgets/empty_state_widget.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/transaction_card.dart';
import 'add_edit_transaction_screen.dart';
import '../providers/transaction_provider.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<TransactionProvider>().loadTransactions();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Транзакції'),
        actions: [
          DropdownButton<String>(
            value: provider.filter,
            items: const [
              DropdownMenuItem(value: 'all', child: Text('Всі')),
              DropdownMenuItem(value: 'income', child: Text('Доходи')),
              DropdownMenuItem(value: 'expense', child: Text('Витрати')),
            ],
            onChanged: (value) {
              if (value != null) provider.setFilter(value);
            },
          ),
        ],
      ),
      body: provider.isLoading
          ? const LoadingWidget()
          : provider.transactions.isEmpty
              ? const EmptyStateWidget(message: 'Немає транзакцій')
              : RefreshIndicator(
                  onRefresh: provider.loadTransactions,
                  child: ListView.builder(
                    itemCount: provider.transactions.length,
                    itemBuilder: (context, index) {
                      final transaction = provider.transactions[index];
                      return TransactionCard(
                        transaction: transaction,
                        onDelete: () => provider.deleteTransaction(transaction.id),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditTransactionScreen(
                                transaction: transaction,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}