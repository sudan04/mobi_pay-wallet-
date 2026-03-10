import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/features/auth/repository/auth_repository.dart';
import 'package:mobi_pay/local_storage/jwt_storage.dart';
import 'package:mobi_pay/network/auth_api_client.dart';
import 'package:mobi_pay/splash_page.dart';

import 'features/auth/bloc/auth_bloc.dart';

void main() {
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              AuthBloc(AuthRepository(AuthApiClient(), JwtStorage())),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: SplashPage(),
    );
  }
}
