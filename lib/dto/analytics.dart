class Analytics {
  final String type;
  final double amount;

  Analytics({required this.type, required this.amount});

  factory Analytics.fromJson(Map<String, dynamic> json) {
    return Analytics(
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
    );
  }
}
