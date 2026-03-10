import 'package:flutter/material.dart';

class UserInfoTile extends StatelessWidget {
  final IconData icon;
  final String value;

  const UserInfoTile({
    super.key,
    required this.icon,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey),
      title: Text(value),
    );
  }
}