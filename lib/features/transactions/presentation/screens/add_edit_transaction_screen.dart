import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/transaction_entity.dart';
import '../providers/transaction_provider.dart';

class AddEditTransactionScreen extends StatefulWidget {
  final TransactionEntity? transaction;

  const AddEditTransactionScreen({super.key, this.transaction});

  @override
  State<AddEditTransactionScreen> createState() => _AddEditTransactionScreenState();
}

class _AddEditTransactionScreenState extends State<AddEditTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();

  late String _type;
  late DateTime _date;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _amountController.text = tx?.amount.toString() ?? '';
    _categoryController.text = tx?.category ?? '';
    _descriptionController.text = tx?.description ?? '';
    _type = tx?.type ?? 'expense';
    _date = tx?.date ?? DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.transaction == null ? 'Додати транзакцію' : 'Редагувати'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Сума'),
                validator: (value) => value == null || value.isEmpty ? 'Введіть суму' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Категорія'),
                validator: (value) => value == null || value.isEmpty ? 'Введіть категорію' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Опис'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _type,
                items: const [
                  DropdownMenuItem(value: 'income', child: Text('Дохід')),
                  DropdownMenuItem(value: 'expense', child: Text('Витрата')),
                ],
                onChanged: (value) => setState(() => _type = value!),
                decoration: const InputDecoration(labelText: 'Тип'),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Дата: ${_date.toString().split(' ').first}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) {
                    setState(() => _date = picked);
                  }
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  if (widget.transaction == null) {
                    await provider.addTransaction(
                      amount: double.parse(_amountController.text),
                      category: _categoryController.text.trim(),
                      description: _descriptionController.text.trim(),
                      date: _date,
                      type: _type,
                    );
                  } else {
                    await provider.updateTransaction(
                      TransactionEntity(
                        id: widget.transaction!.id,
                        amount: double.parse(_amountController.text),
                        category: _categoryController.text.trim(),
                        description: _descriptionController.text.trim(),
                        date: _date,
                        type: _type,
                      ),
                    );
                  }

                  if (mounted) Navigator.pop(context);
                },
                child: const Text('Зберегти'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}