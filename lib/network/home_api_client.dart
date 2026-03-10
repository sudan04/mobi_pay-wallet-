import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/current_user.dart';
import 'package:mobi_pay/dto/transaction_list_response.dart';

class HomeApiClient {
  final http.Client httpClient;
  final String baseUrl = UrlConstant.baseUrl;

  HomeApiClient({http.Client? client}) : httpClient = client ?? http.Client();

  Future<CurrentUser> fetchCurrentUser(String token) async {
    print("==============");
    final response = await httpClient.get(
      Uri.parse('$baseUrl/v1/api/users/current'),
      headers: {'Authorization': "Bearer $token"},
    );

    if (response.statusCode != 200) {
      print(response.statusCode);
      throw Exception('Failed to fetch current user');
    }

    final jsonData = jsonDecode(response.body)['data'];
    return CurrentUser.fromJson(jsonData);
  }

  Future<List<TransactionListResponse>> fetchTransactions(
    String token,
    String? filter,
  ) async {
    final uri = Uri.parse('$baseUrl/v1/api/transactions').replace(
      queryParameters: {
        if (filter != null && filter.trim().isNotEmpty) 'filter': filter,
      },
    );

    final response = await httpClient.get(
      uri,
      headers: {'Authorization': 'Bearer $token'},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch transactions');
    }

    final List data = jsonDecode(response.body)['data'];
    return data.map((e) => TransactionListResponse.fromJson(e)).toList();
  }
}
