class TransactionRequestDto {
  final double amount;
  final String description;
  final String phoneNumber;
  final String pin;

  TransactionRequestDto({
    required this.amount,
    required this.description,
    required this.phoneNumber,
    required this.pin,
  });

  Map<String, dynamic> toJson() {
    return {
      "amount": amount,
      "description": description,
      "phoneNumber": phoneNumber,
      "pin": pin,
    };
  }
}
