class UserDto {
  final int id;
  final String userName;
  final String email;
  final String phoneNumber;
  final String profile;
  final String createdAt;

  UserDto({
    required this.id,
    required this.userName,
    required this.email,
    required this.phoneNumber,
    required this.profile,
    required this.createdAt,
  });

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'],
      userName: json['userName'],
      email: json['email'],
      phoneNumber: json['phoneNumber'],
      profile: json['profile'],
      createdAt: json['createdAt'],
    );
  }
}
