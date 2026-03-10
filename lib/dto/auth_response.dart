import 'user_dto.dart';

class AuthResponse {
  final String jwtToken;
  final String message;
  final UserDto user;
  final int walletId;

  AuthResponse({
    required this.jwtToken,
    required this.message,
    required this.user,
    required this.walletId,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      jwtToken: json['jwtToken'],
      message: json['message'],
      user: UserDto.fromJson(json['user']),
      walletId: json['walletId'],
    );
  }
}
