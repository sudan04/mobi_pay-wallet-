import 'package:mobi_pay/dto/auth_response.dart';
import 'package:mobi_pay/dto/login_request.dart';
import 'package:mobi_pay/dto/response_dto.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/model/user.dart';
import 'package:mobi_pay/network/auth_api_client.dart';

class AuthRepository {
  final AuthApiClient apiClient;
  final JwtStorage tokenStorage;

  AuthRepository(this.apiClient, this.tokenStorage);

  Future<ResponseDto<AuthResponse>> signup(User user) async {
    final response = await apiClient.signup(user);

    // Save JWT
    await tokenStorage.saveToken(response.data.jwtToken);

    return response;
  }

  Future<ResponseDto<AuthResponse>> signin(LoginRequest request) async {
    final response = await apiClient.signin(request);

    await tokenStorage.saveToken(response.data.jwtToken);

    return response;
  }
}
