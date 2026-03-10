import 'package:mobi_pay/dto/current_user.dart';
import 'package:mobi_pay/dto/transaction_list_response.dart';
import 'package:mobi_pay/network/home_api_client.dart';

class HomeRepository {
  final HomeApiClient apiClient;

  HomeRepository({required this.apiClient});

  Future<CurrentUser> getCurrentUser(String token) async {
    return await apiClient.fetchCurrentUser(token);
  }

  Future<List<TransactionListResponse>> getTransactions(String token, String? filter) async {
    return await apiClient.fetchTransactions(token, filter);
  }
}
