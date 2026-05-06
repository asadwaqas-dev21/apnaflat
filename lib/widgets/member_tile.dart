import 'package:flutter/material.dart';
import 'package:iconsax_flutter/iconsax_flutter.dart';
import '../models/user_model.dart';

/// List tile showing a member's name, role badge, and balance.
class MemberTile extends StatelessWidget {
  final UserModel user;
  final double balance;

  const MemberTile({
    super.key,
    required this.user,
    required this.balance,
  });

  @override
  Widget build(BuildContext context) {
    final isPositive = balance >= 0;
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.dividerColor.withValues(alpha: 0.12)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.12),
          child: Text(
            initial,
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Row(
          children: [
            Text(user.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(width: 8),
            if (user.isAdmin)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Admin',
                  style: TextStyle(
                    fontSize: 10,
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
        subtitle: Text(
          isPositive
              ? 'To Receive: Rs ${balance.abs().toStringAsFixed(0)}'
              : 'To Pay: Rs ${balance.abs().toStringAsFixed(0)}',
          style: TextStyle(
            color: isPositive ? Colors.green.shade700 : Colors.red.shade700,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
        trailing: Icon(
          isPositive
              ? Iconsax.arrow_circle_down_copy
              : Iconsax.arrow_circle_up_copy,
          color: isPositive ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
