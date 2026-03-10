import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/load_money_request.dart';
import 'package:mobi_pay/dto/payment_response.dart';
import 'package:mobi_pay/dto/transaction_request_dto.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';

class TransactionRepository {
  final String baseUrl = UrlConstant.baseUrl;
  final JwtStorage tokenStorage;

  TransactionRepository({required this.tokenStorage});

  /// Create load money transaction & get Stripe checkout URL
  Future<PaymentResponse> loadMoney(double amount, String description) async {
    final jwt = await tokenStorage.getToken();
    if (jwt == null) throw Exception("User not logged in");

    final request = LoadMoneyRequest(amount: amount, description: description);
    final response = await http.post(
      Uri.parse("$baseUrl/v1/api/transactions/load-money"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwt",
      },
      body: jsonEncode(request.toJson()),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 && decoded['status'] == true) {
      return PaymentResponse.fromJson(decoded['data']);
    } else {
      throw Exception(decoded['message'] ?? "Failed to load money");
    }
  }

  /// Update transaction status after Stripe callback
  Future<void> updateTransaction(String transactionId, bool isSuccess) async {
    final jwt = await tokenStorage.getToken();
    if (jwt == null) throw Exception("User not logged in");

    final response = await http.patch(
      Uri.parse(
        "$baseUrl/v1/api/transactions/update-transaction/$transactionId/isSuccess/$isSuccess",
      ),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwt",
      },
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 && decoded['status'] == true) {
      // Successfully updated
      return;
    } else {
      throw Exception(decoded['message'] ?? "Failed to update transaction");
    }
  }

  Future<String> transferMoney(TransactionRequestDto request) async {
    final jwt = await tokenStorage.getToken();
    if (jwt == null) throw Exception("User not logged in");

    final response = await http.post(
      Uri.parse("$baseUrl/v1/api/transactions/transfer"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $jwt",
      },
      body: jsonEncode(request.toJson()),
    );

    final decoded = jsonDecode(response.body);

    if (response.statusCode == 200 && decoded['status'] == true) {
      return decoded['data'];
    } else {
      throw Exception(decoded['message'] ?? "Transfer failed");
    }
  }
}
