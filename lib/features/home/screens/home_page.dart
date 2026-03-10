import 'package:flutter/material.dart';
import 'package:mobi_pay/dto/current_user.dart';
import 'package:mobi_pay/dto/transaction_list_response.dart';
import 'package:mobi_pay/features/home/repository/home_repository.dart';
import 'package:mobi_pay/features/home/widgets/quick_action_row.dart';
import 'package:mobi_pay/features/home/widgets/wallet_card.dart';
import 'package:mobi_pay/features/transaction/screens/add_money_page.dart';
import 'package:mobi_pay/features/transaction/screens/send_money_page.dart';
import 'package:mobi_pay/helpers/bottom_nav_helper.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/network/home_api_client.dart';
import 'package:mobi_pay/shared/widgets/app_bottom_nav.dart';
import 'package:mobi_pay/shared/widgets/transaction_tile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final JwtStorage storage = JwtStorage();
  late final HomeRepository repository;

  CurrentUser? currentUser;
  List<TransactionListResponse>? transactions;
  bool loading = true;
  String? firstName;

  @override
  void initState() {
    super.initState();
    repository = HomeRepository(apiClient: HomeApiClient());
    _loadData();
  }

  Future<void> _loadData() async {
    final token = await storage.getToken();
    if (token == null) return;

    try {
      final user = await repository.getCurrentUser(token);
      final txs = await repository.getTransactions(token, null);
      final splitName = user.userName.split(" ");
      setState(() {
        currentUser = user;
        transactions = txs;
        firstName = splitName[0];
        loading = false;
      });
    } catch (_) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (currentUser == null || transactions == null) {
      return const Scaffold(body: Center(child: Text('Failed to load data')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              "assets/images/mobipay_logo.png",
              height: 50,
              fit: BoxFit.contain,
            ),
            Text('Hello, '),
            Text(
              '$firstName 👋',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WalletCard(
              balance: currentUser!.balance,
              onAdd: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddMoneyPage(
                      availableBalance: currentUser?.balance ?? 0,
                    ),
                  ),
                );
                _loadData();
              },
              onSend: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SendMoneyPage(
                      availableBalance: currentUser?.balance ?? 0.00,
                    ),
                  ),
                );
              },
              onRefreshed: _loadData,
            ),

            const SizedBox(height: 20),

            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            QuickActionsRow(currentUser: currentUser!),

            const SizedBox(height: 28),
            const Text(
              'Recent Transactions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),
            ListView.separated(
              scrollDirection: Axis.vertical,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: transactions!.length,
              separatorBuilder: (_, __) => const Divider(),
              itemBuilder: (_, index) =>
                  TransactionTile(transaction: transactions![index]),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(
        selectedIndex: 0,
        onChanged: (i) => BottomNavHelper.handleBottomNavTap(
          context: context,
          currentIndex: 0,
          tappedIndex: i,
        ),
      ),
    );
  }
}
