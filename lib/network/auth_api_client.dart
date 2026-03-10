import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/auth_response.dart';
import 'package:mobi_pay/dto/login_request.dart';
import 'package:mobi_pay/dto/response_dto.dart';
import 'package:mobi_pay/model/user.dart';

class AuthApiClient {
  final String baseUrl = UrlConstant.baseUrl;
  final http.Client _client;

  AuthApiClient({http.Client? client}) : _client = client ?? http.Client();

  // ===============================
  // SIGNUP WITH IMAGE UPLOAD
  // ===============================
  Future<ResponseDto<AuthResponse>> signup(User user) async {
    User finalUser = user;

    // ===============================
    // 1️⃣ Upload image if local path
    // ===============================
    if (user.profile != null && user.profile!.startsWith('/')) {
      final imageFile = File(user.profile!);

      final uploadUri = Uri.parse("$baseUrl/v1/auth/image");

      var request = http.MultipartRequest("POST", uploadUri);
      request.files.add(
        await http.MultipartFile.fromPath("profile", imageFile.path),
      );

      var uploadResponse = await request.send();

      final responseBody = await uploadResponse.stream.bytesToString();
      final decoded = jsonDecode(responseBody);

      final imageResponse = ResponseDto<String>.fromJson(
        decoded,
        (json) => json as String,
      );

      if (uploadResponse.statusCode == 200 && imageResponse.status == true) {
        // Replace local path with backend filename
        finalUser = user.copyWith(profile: imageResponse.data);
      } else {
        throw Exception(imageResponse.message);
      }
    }

    // Call signup API
    // ===============================
    final response = await _client.post(
      Uri.parse("$baseUrl/v1/auth/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(finalUser.toJson()),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 && decoded["status"] == true) {
      return ResponseDto<AuthResponse>.fromJson(
        decoded,
        (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
      );
    } else {
      throw Exception(decoded["message"]);
    }
  }

  Future<ResponseDto<AuthResponse>> signin(LoginRequest request) async {
    final response = await _client.post(
      Uri.parse("$baseUrl/v1/auth/signin"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(request.toJson()),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 && decoded["status"] == true) {
      return ResponseDto<AuthResponse>.fromJson(
        decoded,
        (json) => AuthResponse.fromJson(json as Map<String, dynamic>),
      );
    } else {
      throw Exception(decoded["message"]);
    }
  }
}
