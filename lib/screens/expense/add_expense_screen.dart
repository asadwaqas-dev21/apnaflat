import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../providers/app_provider.dart';
import '../../models/expense_model.dart';

/// Form screen for creating or editing an expense / settlement.
class AddExpenseScreen extends StatefulWidget {
  final ExpenseModel? expenseToEdit;
  final bool isSettlementMode; // If true, member is paying their debt

  const AddExpenseScreen({
    super.key,
    this.expenseToEdit,
    this.isSettlementMode = false,
  });

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late TextEditingController _descriptionController;
  String? _selectedPaidByUserId;
  String _selectedCategory = 'other';
  late bool _isSettlement;

  @override
  void initState() {
    super.initState();
    final expense = widget.expenseToEdit;
    _isSettlement = widget.isSettlementMode || (expense?.isSettlement ?? false);
    
    _titleController = TextEditingController(
      text: expense?.title ?? (_isSettlement ? 'Debt Settlement' : '')
    );
    _amountController = TextEditingController(
      text: expense?.amount.toString() ?? ''
    );
    _descriptionController = TextEditingController(
      text: expense?.description ?? ''
    );
    _selectedPaidByUserId = expense?.paidByUserId;
    _selectedCategory = expense?.category ?? 'other';
    
    // If settlement mode, auto-select current user as payer
    if (_isSettlement && _selectedPaidByUserId == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() {
          _selectedPaidByUserId = context.read<AppProvider>().currentUser?.id;
        });
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _submitExpense() async {
    if (!_formKey.currentState!.validate() || _selectedPaidByUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    final provider = context.read<AppProvider>();
    final isEditing = widget.expenseToEdit != null;

    if (isEditing) {
      final updated = ExpenseModel(
        id: widget.expenseToEdit!.id,
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        category: _selectedCategory,
        isSettlement: _isSettlement,
        description: _descriptionController.text.trim(),
        paidByUserId: _selectedPaidByUserId!,
        createdAt: widget.expenseToEdit!.createdAt,
        status: widget.expenseToEdit!.status,
      );
      await provider.updateExpense(updated);
    } else {
      await provider.addExpense(
        title: _titleController.text.trim(),
        amount: double.parse(_amountController.text.trim()),
        category: _selectedCategory,
        isSettlement: _isSettlement,
        description: _descriptionController.text.trim(),
        paidByUserId: _selectedPaidByUserId!,
      );
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isEditing
            ? '✓ Record updated!'
            : (_isSettlement 
                ? (provider.isOffline ? '✓ Payment saved! Will sync when online.' : '✓ Payment submitted for approval!')
                : (provider.isOffline ? '✓ Expense saved! Will sync when online.' : '✓ Expense submitted!'))),
        backgroundColor: provider.isOffline ? Colors.orange.shade800 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<AppProvider>();
    final isEditing = widget.expenseToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isSettlement ? 'Record Payment' : (isEditing ? 'Edit Expense' : 'Add Expense')),
        leading: IconButton(
          icon: const Icon(Iconsax.arrow_left_2_copy),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_isSettlement) ...[
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    hintText: 'e.g. Electricity Bill',
                    prefixIcon: const Icon(Iconsax.receipt_copy),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Enter a title' : null,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: _isSettlement ? 'Payment Amount (Rs)' : 'Amount (Rs)',
                  hintText: 'e.g. 5000',
                  prefixIcon: const Icon(Iconsax.money_3_copy),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Enter amount';
                  final n = double.tryParse(v.trim());
                  if (n == null || n <= 0) return 'Enter a valid amount';
                  return null;
                },
              ),
              if (!_isSettlement) ...[
                const SizedBox(height: 16),
                const Text('Category', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: ExpenseCategory.values.map((cat) {
                    final isSelected = _selectedCategory == cat.name;
                    return ChoiceChip(
                      label: Text(cat.name[0].toUpperCase() + cat.name.substring(1)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedCategory = cat.name);
                      },
                    );
                  }).toList(),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Optional Note',
                  hintText: _isSettlement ? 'Message to Admin...' : 'Details...',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 40),
                    child: Icon(Iconsax.document_text_copy),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
              if (provider.isAdmin && !_isSettlement) ...[
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedPaidByUserId,
                  decoration: InputDecoration(
                    labelText: 'Paid By',
                    prefixIcon: const Icon(Iconsax.user_copy),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  items: provider.allUsers.map((u) {
                    return DropdownMenuItem(value: u.id, child: Text(u.name));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedPaidByUserId = v),
                  validator: (v) => v == null ? 'Select who paid' : null,
                ),
              ],
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _submitExpense,
                icon: Icon(_isSettlement ? Iconsax.card_send_copy : (isEditing ? Iconsax.save_2_copy : Iconsax.send_1_copy)),
                label: Text(
                  _isSettlement 
                    ? 'Confirm Payment' 
                    : (isEditing ? 'Save Changes' : 'Submit for Approval'),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  backgroundColor: _isSettlement ? Colors.green.shade700 : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
