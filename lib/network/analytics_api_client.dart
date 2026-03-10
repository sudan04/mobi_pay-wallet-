import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/analytics.dart';

class AnalyticsApiClient {
  final http.Client _client;
  final String baseUrl = UrlConstant.baseUrl;

  AnalyticsApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<List<Analytics>> fetchMonthlyAnalytics(String token) async {
    print("==========================");
    final response = await _client.get(
      Uri.parse('$baseUrl/v1/api/transactions/analytics'),
      headers: {'Authorization': "Bearer $token", 'Content-Type': 'application/json'},
    );

    print("${response.statusCode}");
    if (response.statusCode == 200) {
      print("${response.statusCode}");
      final body = jsonDecode(response.body);
      final List list = body['data'];

      return list.map((e) => Analytics.fromJson(e)).toList();
    } else {
      throw Exception('Failed to load analytics');
    }
  }
}
