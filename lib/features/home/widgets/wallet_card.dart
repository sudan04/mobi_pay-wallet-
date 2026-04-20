import 'package:flutter/material.dart';

class WalletCard extends StatelessWidget {
  final double balance;
  final VoidCallback onAdd;
  final VoidCallback onSend;
  final VoidCallback onRefreshed;

  const WalletCard({
    super.key,
    required this.balance,
    required this.onAdd,
    required this.onSend,
    required this.onRefreshed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('TOTAL WALLET BALANCE', style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '\$${balance.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: onRefreshed,
                icon: const Icon(Icons.refresh, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              ElevatedButton(onPressed: onAdd, child: const Text('Add Money')),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: onSend,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white.withOpacity(0.1),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Send Money'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
