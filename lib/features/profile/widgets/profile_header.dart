import 'package:flutter/material.dart';
import 'package:mobi_pay/constants/url_constat.dart';
import 'package:mobi_pay/dto/user_dto.dart';

class ProfileHeader extends StatelessWidget {
  final UserDto user;
  const ProfileHeader({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 48,
              backgroundImage: NetworkImage(
                "${UrlConstant.baseUrl}/images/${user.profile}",
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Colors.green,
                child: const Icon(Icons.check, size: 12, color: Colors.white),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          user.userName,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
