class User {
  final String? userName;
  final String? phoneNumber;
  final String? email;
  final String? password;
  final String? pin;
  final String? profile;

  User({
    this.userName,
    this.phoneNumber,
    this.email,
    this.password,
    this.pin,
    this.profile,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userName: json['userName'] as String?,
      phoneNumber: json['phoneNumber'] as String?,
      email: json['email'] as String?,
      password: json['password'] as String?,
      pin: json['pin'] as String?,
      profile: json['profile'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userName': userName,
      'phoneNumber': phoneNumber,
      'email': email,
      'password': password,
      'pin': pin,
      'profile': profile,
    };
  }

  /// Copy with method for immutability
  User copyWith({
    String? userName,
    String? phoneNumber,
    String? email,
    String? password,
    String? pin,
    String? profile,
  }) {
    return User(
      userName: userName ?? this.userName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      password: password ?? this.password,
      pin: pin ?? this.pin,
      profile: profile ?? this.profile,
    );
  }
}
