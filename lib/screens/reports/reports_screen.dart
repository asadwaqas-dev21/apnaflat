import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../../providers/app_provider.dart';
import '../../services/report_service.dart';
import '../../widgets/expense_card.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  DateTime _selectedDate = DateTime.now();
  bool _isExporting = false;

  void _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      helpText: 'Select Month',
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _exportExcel(AppProvider provider) async {
    setState(() => _isExporting = true);
    
    final monthName = DateFormat('MMMM_yyyy').format(_selectedDate);
    final monthExpenses = provider.allExpenses.where((e) {
      return e.createdAt.month == _selectedDate.month &&
             e.createdAt.year == _selectedDate.year;
    }).toList();

    await ReportService.generateMonthlyExcel(
      monthName: monthName,
      expenses: monthExpenses,
      users: provider.allUsers,
    );

    setState(() => _isExporting = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final theme = Theme.of(context);
    final monthStr = DateFormat('MMMM yyyy').format(_selectedDate);

    final monthExpenses = provider.allExpenses.where((e) {
      return e.createdAt.month == _selectedDate.month &&
             e.createdAt.year == _selectedDate.year;
    }).toList();

    final approved = monthExpenses.where((e) => e.status.name == 'approved').toList();
    final totalApproved = approved.fold(0.0, (sum, e) => sum + e.amount);

    return Column(
      children: [
        // ── Month Picker & Export ──
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: _pickMonth,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Iconsax.calendar_1_copy, size: 20),
                        const SizedBox(width: 10),
                        Text(
                          monthStr,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isExporting ? null : () => _exportExcel(provider),
                  icon: _isExporting 
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Iconsax.document_download_copy, size: 18),
                  label: const Text('Excel'),
                ),
              ),
            ],
          ),
        ),

        // ── Monthly Summary Card ──
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Icon(Iconsax.wallet_3_copy, color: Color(0xFF4B49AC)),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Approved Expenses',
                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Rs ${totalApproved.toStringAsFixed(0)}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Per Member',
                    style: theme.textTheme.labelSmall,
                  ),
                  Text(
                    'Rs ${(totalApproved / provider.allUsers.length).toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // ── Monthly Transaction List ──
        Expanded(
          child: monthExpenses.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Iconsax.document_text_copy, size: 64, color: theme.dividerColor),
                      const SizedBox(height: 12),
                      const Text('No expenses recorded for this month'),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: monthExpenses.length,
                  itemBuilder: (context, i) {
                    return ExpenseCard(expense: monthExpenses[i]);
                  },
                ),
        ),
      ],
    );
  }
}
