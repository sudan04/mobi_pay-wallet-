import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

class AppBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const AppBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black12)],
      ),
      child: GNav(
        selectedIndex: selectedIndex,
        gap: 8,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        color: Colors.grey,
        activeColor: Colors.blue,
        tabBackgroundColor: Colors.blue.withOpacity(0.1),
        onTabChange: onChanged,
        tabs: const [
          GButton(icon: Icons.home, text: 'Home'),
          GButton(icon: Icons.receipt_long, text: 'Statement'),
          GButton(icon: Icons.bar_chart, text: 'Analytics'),
          GButton(icon: Icons.person, text: 'Profile'),
        ],
      ),
    );
  }
}
