import 'package:mobi_pay/dto/change_password_request.dart';
import 'package:mobi_pay/dto/user_dto.dart';
import 'package:mobi_pay/network/user_details_api_client.dart';

class UserDetailsRepository {
  final UserDetailsApiClient userDetailsApiClient;

  UserDetailsRepository({required this.userDetailsApiClient});

  Future<UserDto> userDetails(String token) async {
    try {
      final userDetails = await userDetailsApiClient.userDetails(token);
      return userDetails;
    } catch (e) {
      throw Exception(e);
    }
  }


  Future<void> changePassword(
    String token,
    ChangePasswordRequest request,
  ) async {
    try {
      await userDetailsApiClient.changePassword(token, request);
    } catch (e) {
      throw Exception(e.toString());
    }
  }
}
