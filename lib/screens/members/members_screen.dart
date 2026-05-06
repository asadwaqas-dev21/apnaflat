import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/app_provider.dart';
import '../../widgets/member_tile.dart';

/// Screen listing all 5 flat members with their balance.
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final users = provider.allUsers;

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 12),
          itemCount: users.length,
          itemBuilder: (context, i) {
            final user = users[i];
            final balance = provider.getBalance(user.id);
            return MemberTile(user: user, balance: balance)
                .animate()
                .fadeIn(delay: (i * 80).ms)
                .slideX(begin: 0.03);
          },
        );
      },
    );
  }
}
