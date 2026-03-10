import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/features/auth/bloc/auth_bloc.dart';
import 'package:mobi_pay/features/auth/screens/login_page.dart';
import 'package:mobi_pay/features/profile/screens/profile_page.dart';
import 'package:mobi_pay/features/transaction/screens/add_money_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthInitial) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Successfully logout"),
                  duration: Duration(seconds: 1),
                ),
              );

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => LoginPage()),
              );
            }
          },
          child: TextButton(
            onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
            child: Text("Logout", style: TextStyle(color: Colors.blue)),
          ),
        ),
      ),
      body: Column(
        children: [
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AddMoneyPage(availableBalance: 4500),
              ),
            ),
            child: Text("AddMoney", style: TextStyle(color: Colors.blue)),
          ),

          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ProfilePage()),
            ),
            child: Text("Profile", style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }
}
