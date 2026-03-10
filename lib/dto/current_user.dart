class CurrentUser {
  final int id;
  final String userName;
  final double balance;
  final String? profile;

  CurrentUser({
    required this.id,
    required this.userName,
    required this.balance,
    this.profile,
  });

  factory CurrentUser.fromJson(Map<String, dynamic> json) {
    return CurrentUser(
      id: json['id'],
      userName: json['userName'],
      balance: (json['balance'] as num).toDouble(),
      profile: json['profile'],
    );
  }
}