import 'package:flutter/material.dart';
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/transaction_list_response.dart';

class TransactionTile extends StatelessWidget {
  final TransactionListResponse transaction;

  const TransactionTile({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final isLoad = transaction.transactionType == 'LOAD';

    final color = isLoad ? Colors.green : Colors.blue;
    final label = isLoad ? 'LOAD' : 'TRANSFER';

    return ListTile(
      leading: isLoad
          ? CircleAvatar(
              backgroundColor: Colors.green.withOpacity(0.1),
              child: const Icon(Icons.arrow_downward, color: Colors.green),
            )
          : CircleAvatar(
              backgroundImage: transaction.user?.profile != null
                  ? NetworkImage(
                      '${UrlConstant.baseUrl}/images/${transaction.user!.profile}',
                    )
                  : null,
              child: transaction.user?.profile == null
                  ? const Icon(Icons.person)
                  : null,
            ),

      title: Text(
        isLoad ? 'Wallet Load' : transaction.user?.userName ?? 'Transfer',
      ),

      subtitle: Text(
        _formatDate(transaction.createdAt),
        style: const TextStyle(fontSize: 12),
      ),

      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '\$${transaction.amount.toStringAsFixed(2)}',
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 11, color: color)),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final localDate = date.toLocal();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final txDate = DateTime(localDate.year, localDate.month, localDate.day);

    if (txDate == today) {
      return 'Today, ${_formatTime(localDate)}';
    }

    if (txDate == yesterday) {
      return 'Yesterday, ${_formatTime(localDate)}';
    }

    return '${_monthName(localDate.month)} ${localDate.day}, ${localDate.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute.toString().padLeft(2, '0');

    final isAm = hour < 12;
    final displayHour = hour == 0
        ? 12
        : hour > 12
        ? hour - 12
        : hour;

    return '$displayHour:$minute ${isAm ? 'AM' : 'PM'}';
  }

  String _monthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return months[month - 1];
  }
}
