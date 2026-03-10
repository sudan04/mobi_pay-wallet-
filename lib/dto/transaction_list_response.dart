import 'user_dto.dart';

class TransactionListResponse {
  final int id;
  final double amount;
  final String status;
  final DateTime createdAt;
  final String transactionType;
  final UserDto? user; // other user (nullable)

  TransactionListResponse({
    required this.id,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.transactionType,
    this.user,
  });

  factory TransactionListResponse.fromJson(Map<String, dynamic> json) {
    return TransactionListResponse(
      id: json['id'],
      amount: (json['amount'] as num).toDouble(),
      status: json['status'],
      createdAt: DateTime.parse(json['createdAt']),
      transactionType: json['transactionType'],
      user: json['user'] != null ? UserDto.fromJson(json['user']) : null,
    );
  }
}
