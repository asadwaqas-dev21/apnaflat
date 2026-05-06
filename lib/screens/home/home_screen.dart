import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/app_provider.dart';
import '../../widgets/balance_hero_card.dart';
import '../../widgets/member_tile.dart';
import '../../widgets/expense_card.dart';

/// Main dashboard showing balance, per-member status, and recent expenses.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final user = provider.currentUser;
        final balance = provider.currentUserBalance;

        return CustomScrollView(
          slivers: [
            // ── Balance Hero Card ──
            SliverToBoxAdapter(
              child: BalanceHeroCard(
                balance: balance,
                userName: user!.name.split(' ').first,
              ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.05),
            ),

            // ── Per-Member Balances ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Text(
                  'Member Balances',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, i) {
                final member = provider.allUsers[i];
                final memberBalance = provider.getBalance(member.id);
                return MemberTile(user: member, balance: memberBalance)
                    .animate()
                    .fadeIn(delay: (100 + i * 60).ms)
                    .slideX(begin: 0.03);
              }, childCount: provider.allUsers.length),
            ),

            // ── Recent Approved Expenses ──
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
                child: Text(
                  'Recent Approved Expenses',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (provider.recentApproved.isEmpty)
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: Text(
                      'No approved expenses yet.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate((context, i) {
                  return ExpenseCard(
                    expense: provider.recentApproved[i],
                  ).animate().fadeIn(delay: (200 + i * 60).ms);
                }, childCount: provider.recentApproved.length),
              ),

            // Bottom padding
            const SliverToBoxAdapter(child: SizedBox(height: 80)),
          ],
        );
      },
    );
  }
}
