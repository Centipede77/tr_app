import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../data/models/transaction_model.dart';
import '../providers/transaction_provider.dart';
import 'add_edit_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<TransactionProvider>().loadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final currency = NumberFormat.currency(locale: 'uk_UA', symbol: '₴');

    return Scaffold(
      body: Column(
        children: [
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Усі'),
                selected: provider.selectedFilter == 'all',
                onSelected: (_) => provider.setFilter('all'),
              ),
              ChoiceChip(
                label: const Text('Доходи'),
                selected: provider.selectedFilter == 'income',
                onSelected: (_) => provider.setFilter('income'),
              ),
              ChoiceChip(
                label: const Text('Витрати'),
                selected: provider.selectedFilter == 'expense',
                onSelected: (_) => provider.setFilter('expense'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.filteredTransactions.isEmpty
                    ? const Center(child: Text('Транзакцій поки немає'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: provider.filteredTransactions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final transaction = provider.filteredTransactions[index];
                          return _TransactionCard(
                            transaction: transaction,
                            amountText: currency.format(transaction.amount),
                            onEdit: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddEditTransactionScreen(
                                    transaction: transaction,
                                  ),
                                ),
                              );
                            },
                            onDelete: () async {
                              final ok = await provider.deleteTransaction(transaction.id);
                              if (!context.mounted) return;
                              if (!ok) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(provider.errorMessage ?? 'Помилка')),
                                );
                              }
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const AddEditTransactionScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Додати'),
      ),
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    required this.transaction,
    required this.amountText,
    required this.onEdit,
    required this.onDelete,
  });

  final TransactionModel transaction;
  final String amountText;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd.MM.yyyy').format(transaction.date);

    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(transaction.isIncome ? Icons.arrow_upward : Icons.arrow_downward),
        ),
        title: Text(transaction.category),
        subtitle: Text(
          '${transaction.description.isEmpty ? 'Без опису' : transaction.description}\n$formattedDate',
        ),
        isThreeLine: true,
        trailing: SizedBox(
          width: 130,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Flexible(
                child: Text(
                  amountText,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: transaction.isIncome ? Colors.green : Colors.red,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') onEdit();
                  if (value == 'delete') onDelete();
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Редагувати')),
                  PopupMenuItem(value: 'delete', child: Text('Видалити')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
