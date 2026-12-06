import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/category.dart';
import '../../models/transaction_model.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descController = TextEditingController();
  String _type = 'expense';
  DateTime _date = DateTime.now();
  Category? _category;
  bool _saving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final amount =
        double.parse(_amountController.text.trim().replaceAll(',', '.'));

    final t = TransactionModel(
      id: '',
      amount: amount,
      date: _date,
      categoryId: _category!.id,
      type: _type,
      description: _descController.text.trim(),
    );
    await context.read<TransactionProvider>().addTransaction(t);

    if (mounted) Navigator.of(context).pop();
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
      );

  Widget _chip(String label, String value) {
    final selected = _type == value;
    final primary = Theme.of(context).colorScheme.primary;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      selectedColor: primary,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.black87,
        fontWeight: FontWeight.w600,
      ),
      shape: StadiumBorder(
        side: BorderSide(color: selected ? primary : const Color(0xFFD5D5CF)),
      ),
      onSelected: (_) => setState(() {
        _type = value;
        _category = null;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categories = context.watch<CategoryProvider>();
    final list = _type == 'income'
        ? categories.incomeCategories
        : categories.expenseCategories;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Nouvelle transaction',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        centerTitle: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _chip('Revenu', 'income'),
                      const SizedBox(width: 8),
                      _chip('Dépense', 'expense'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _label('Montant (DT)'),
                  TextFormField(
                    controller: _amountController,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(hintText: '0,00'),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                      if (n == null || n <= 0) {
                        return 'Entrez un montant valide';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _label('Catégorie'),
                  DropdownButtonFormField<Category>(
                    key: ValueKey(_type),
                    initialValue: _category,
                    hint: const Text('Choisir une catégorie'),
                    items: list
                        .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c.name)))
                        .toList(),
                    onChanged: (c) => setState(() => _category = c),
                    validator: (c) =>
                        c == null ? 'Choisissez une catégorie' : null,
                  ),
                  if (list.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text(
                        "Aucune catégorie de ce type. Créez-en une d'abord.",
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _label('Date'),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD5D5CF)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(DateFormat('dd/MM/yyyy').format(_date)),
                          ),
                          const Icon(Icons.calendar_today_outlined, size: 20),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _label('Description (optionnel)'),
                  TextFormField(
                    controller: _descController,
                    decoration:
                        const InputDecoration(hintText: 'Ex: Courses du samedi'),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _saving ? null : _save,
                    child: const Text(
                      'Enregistrer',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}