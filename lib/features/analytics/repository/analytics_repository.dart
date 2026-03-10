import 'package:mobi_pay/dto/analytics.dart';
import 'package:mobi_pay/network/analytics_api_client.dart';

class AnalyticsRepository {
  final AnalyticsApiClient apiClient;

  AnalyticsRepository(this.apiClient);

  Future<List<Analytics>> getMonthlyAnalytics(String token) {
    return apiClient.fetchMonthlyAnalytics(token);
  }
}
