class Transaction {
  final int id;
  final double amount;
  final String transactionType;
  final DateTime createdAt;
  final int? fromUserId;
  final int? toUserId;
  final String? otherUserName;

  Transaction({
    required this.id,
    required this.amount,
    required this.transactionType,
    required this.createdAt,
    this.fromUserId,
    this.toUserId,
    this.otherUserName,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      transactionType: json['transactionType'],
      createdAt: DateTime.parse(json['createdAt']),
      fromUserId: json['sender']?['id'],
      toUserId: json['receiver']?['id'],
      otherUserName:
          json['fromUser']?['userName'] ?? json['toUser']?['userName'],
    );
  }
}

extension TransactionX on Transaction {
  bool isIncoming(int currentUserId) {
    if (transactionType == 'LOAD') return true;
    return toUserId == currentUserId;
  }
}
