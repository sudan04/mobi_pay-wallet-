import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/change_password_request.dart';
import 'package:mobi_pay/dto/user_dto.dart';

class UserDetailsApiClient {
  final String baseUrl = UrlConstant.baseUrl;
  final http.Client _client;

  UserDetailsApiClient({http.Client? client})
    : _client = client ?? http.Client();

  Future<UserDto> userDetails(String jwt) async {
    final response = await _client.get(
      Uri.parse("$baseUrl/v1/api/users/details"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwt",
      },
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final userDto = UserDto.fromJson(data["data"]);
      return userDto;
    } else {
      throw Exception("Failed to load user details");
    }
  }

  Future<void> changePassword(String jwt, ChangePasswordRequest request) async {
    final response = await _client.patch(
      Uri.parse("$baseUrl/v1/api/users/change-password"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwt",
      },
      body: jsonEncode(request.toJson()),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode != 200 || decoded["status"] != true) {
      throw Exception(decoded["message"] ?? "Password change failed");
    }
  }
}
