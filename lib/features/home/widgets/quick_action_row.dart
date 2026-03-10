import 'package:flutter/material.dart';
import 'package:mobi_pay/dto/current_user.dart';
import 'package:mobi_pay/features/analytics/screens/analytics_page.dart';
import 'package:mobi_pay/features/home/widgets/quick_action_button.dart';
import 'package:mobi_pay/features/statements/screens/statements_page.dart';
import 'package:mobi_pay/features/transaction/screens/add_money_page.dart';
import 'package:mobi_pay/features/transaction/screens/send_money_page.dart';

class QuickActionsRow extends StatelessWidget {
  final CurrentUser currentUser;
  const QuickActionsRow({super.key, required this.currentUser});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        QuickActionButton(
          icon: Icons.add,
          label: 'Load',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    AddMoneyPage(availableBalance: currentUser.balance),
              ),
            );
          },
        ),
        QuickActionButton(
          icon: Icons.send,
          label: 'Transfer',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    SendMoneyPage(availableBalance: currentUser.balance),
              ),
            );
          },
        ),
        QuickActionButton(
          icon: Icons.receipt_long,
          label: 'Statement',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => StatementPage()),
            );
          },
        ),
        QuickActionButton(
          icon: Icons.bar_chart,
          label: 'Analytics',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AnalyticsPage()),
            );
          },
        ),
      ],
    );
  }
}
