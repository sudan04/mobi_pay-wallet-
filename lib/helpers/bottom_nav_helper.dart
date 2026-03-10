import 'package:flutter/material.dart';
import 'package:mobi_pay/features/analytics/screens/analytics_page.dart';
import 'package:mobi_pay/features/home/screens/home_page.dart';
import 'package:mobi_pay/features/profile/screens/profile_page.dart';
import 'package:mobi_pay/features/statements/screens/statements_page.dart';

class BottomNavHelper {
  static void handleBottomNavTap({
    required BuildContext context,
    required int currentIndex,
    required int tappedIndex,
  }) {
    if (tappedIndex == currentIndex) return;

    late final Widget page;

    switch (tappedIndex) {
      case 0:
        page = const HomePage();
        break;
      case 1:
        page = const StatementPage();
        break;
      case 2:
        page = const AnalyticsPage();
        break;
      case 3:
        page = const ProfilePage();
        break;
      default:
        return;
    }

    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => page));
  }
}
