// lib/features/analytics/ui/analytics_page.dart

import 'package:flutter/material.dart';
import 'package:mobi_pay/dto/analytics.dart';
import 'package:mobi_pay/features/analytics/widgets/analytics_summary_card.dart';
import 'package:mobi_pay/features/analytics/widgets/transaction_chart.dart';
import 'package:mobi_pay/helpers/bottom_nav_helper.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/network/analytics_api_client.dart';
import 'package:mobi_pay/shared/widgets/app_bottom_nav.dart';
import 'package:mobi_pay/features/analytics/repository/analytics_repository.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  late Future<List<Analytics>> _analyticsFuture;
  final JwtStorage storage = JwtStorage();

  late AnalyticsRepository _repository;

  @override
  void initState() {
    super.initState();

    _repository = AnalyticsRepository(AnalyticsApiClient());

    _analyticsFuture = _fetchAnalytics();
  }

  Future<List<Analytics>> _fetchAnalytics() async {
    final token = await storage.getToken();
    return _repository.getMonthlyAnalytics(token!);
  }

  double _getAmount(List<Analytics> analytics, String type) {
    return analytics
        .firstWhere(
          (e) => e.type == type,
          orElse: () => Analytics(type: type, amount: 0),
        )
        .amount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),

      body: FutureBuilder<List<Analytics>>(
        future: _analyticsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Failed to load analytics',
                style: TextStyle(color: Colors.red),
              ),
            );
          }

          final analytics = snapshot.data ?? [];

          final load = _getAmount(analytics, 'LOAD');
          final sent = _getAmount(analytics, 'SENT');
          final received = _getAmount(analytics, 'RECEIVED');

          final total = sent + received;
          final double sentRatio = total == 0 ? 0 : sent / total;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This Month',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                /// Summary cards
                Row(
                  children: [
                    AnalyticsSummaryCard(
                      title: 'LOAD',
                      amount: load,
                      icon: Icons.add,
                      color: Colors.blue,
                    ),
                    const SizedBox(width: 8),
                    AnalyticsSummaryCard(
                      title: 'SENT',
                      amount: sent,
                      icon: Icons.arrow_upward,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(width: 8),
                    AnalyticsSummaryCard(
                      title: 'RECEIVED',
                      amount: received,
                      icon: Icons.arrow_downward,
                      color: Colors.green,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                /// Breakdown chart
                TransactionBreakdownCard(sent: sent, received: received),

                const SizedBox(height: 24),

                /// Insight Card (NEW)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    color: Colors.blue.shade50,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.insights, color: Colors.blue),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          received > sent
                              ? 'Great job! You received more than you sent this month.'
                              : 'You sent more than you received this month. Keep an eye on spending.',
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// Progress Indicator (NEW)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Spending vs Receiving',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: sentRatio,
                        minHeight: 10,
                        backgroundColor: Colors.green.withOpacity(0.2),
                        valueColor: const AlwaysStoppedAnimation(
                          Colors.redAccent,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${(sentRatio * 100).toStringAsFixed(1)}% spent',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),

                const SizedBox(height: 40), // 👈 fills tall screens nicely
              ],
            ),
          );
        },
      ),

      bottomNavigationBar: AppBottomNav(
        selectedIndex: 2,
        onChanged: (i) {
          BottomNavHelper.handleBottomNavTap(
            context: context,
            currentIndex: 2,
            tappedIndex: i,
          );
        },
      ),
    );
  }
}
