class LoadMoneyRequest {
  final double amount;
  final String description;

  LoadMoneyRequest({required this.amount, required this.description});

  Map<String, dynamic> toJson() => {
    "amount": amount,
    "description": description,
  };
}
