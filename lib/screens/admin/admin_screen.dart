import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../models/expense_model.dart';
import '../../providers/app_provider.dart';
import '../../widgets/expense_card.dart';

/// Admin-only screen showing pending expenses with Approve/Reject actions.
/// Also includes filter tabs: All / Pending / Approved / Rejected.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// Filter expenses by the selected tab.
  List<ExpenseModel> _getFiltered(AppProvider provider, int tabIndex) {
    return switch (tabIndex) {
      0 => provider.allExpenses,
      1 => provider.pendingExpenses,
      2 => provider.approvedExpenses,
      3 => provider.rejectedExpenses,
      _ => provider.allExpenses,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        // Guard: only admin can see this screen.
        if (!provider.isAdmin) {
          return const Center(
            child: Text(
              'Admin access only.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return Column(
          children: [
            // ── Filter Tabs ──
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest
                    .withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                controller: _tabController,
                onTap: (_) => setState(() {}),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                labelStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
                tabs: [
                  Tab(text: 'All (${provider.allExpenses.length})'),
                  Tab(text: 'Pending (${provider.pendingExpenses.length})'),
                  Tab(text: 'Approved (${provider.approvedExpenses.length})'),
                  Tab(text: 'Rejected (${provider.rejectedExpenses.length})'),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // ── Expense List ──
            Expanded(
              child: Builder(
                builder: (context) {
                  final filtered =
                      _getFiltered(provider, _tabController.index);

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inbox_rounded,
                              size: 48,
                              color: theme.colorScheme.onSurfaceVariant
                                  .withValues(alpha: 0.3)),
                          const SizedBox(height: 12),
                          Text(
                            'No expenses here.',
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final expense = filtered[i];
                      return ExpenseCard(
                        expense: expense,
                        // Show approve/reject buttons only for pending expenses
                        trailing: expense.status == ExpenseStatus.pending
                            ? Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          provider.rejectExpense(expense.id),
                                      icon: const Icon(Icons.close_rounded,
                                          size: 18),
                                      label: const Text('Reject'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                        side:
                                            const BorderSide(color: Colors.red),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton.icon(
                                      onPressed: () =>
                                          provider.approveExpense(expense.id),
                                      icon: const Icon(Icons.check_rounded,
                                          size: 18),
                                      label: const Text('Approve'),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: Colors.green,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )
                            : null,
                      ).animate().fadeIn(delay: (i * 60).ms);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
