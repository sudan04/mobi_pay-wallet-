import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/features/auth/bloc/auth_bloc.dart';
import 'package:mobi_pay/features/auth/cubit/login_form_cubit.dart';
import 'package:mobi_pay/features/auth/cubit/signup_form_cubit.dart';
import 'package:mobi_pay/features/auth/screens/signup_page.dart';
import 'package:mobi_pay/features/auth/validators/login_validators.dart';
import 'package:mobi_pay/features/auth/widgets/login_button.dart';
import 'package:mobi_pay/features/home/screens/home_page.dart';
import 'package:mobi_pay/shared/widgets/custom_password_field.dart';
import 'package:mobi_pay/shared/widgets/custom_text_form_field.dart';

class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [BlocProvider(create: (_) => LoginFormCubit())],
      child: Scaffold(
        body: BlocListener<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Login Successful"),
                  duration: Duration(seconds: 1),
                ),
              );
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => HomePage()),
              );
            }

            if (state is AuthFailure) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Top content
                                Column(
                                  children: [
                                    const SizedBox(height: 40),

                                    /// Logo
                                    Center(
                                      child: Image.asset(
                                        "assets/images/mobipay_logo.png",
                                        height: 120,
                                        fit: BoxFit.contain,
                                      ),
                                    ),

                                    const SizedBox(height: 20),

                                    const Text(
                                      "Welcome Back",
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(height: 10),

                                    const Text(
                                      "Log in to manage your digital wallet",
                                      textAlign: TextAlign.center,
                                    ),

                                    const SizedBox(height: 40),

                                    /// Phone Field
                                    BlocBuilder<LoginFormCubit, LoginFormState>(
                                      builder: (context, formState) {
                                        final formCubit = context
                                            .read<LoginFormCubit>();

                                        return CustomTextFormField(
                                          labelText: "Phone Number",
                                          hintText: "9800000000",
                                          keyboardType: TextInputType.phone,
                                          prefixIcon: Icons.phone,
                                          onChanged: formCubit.emailChanged,
                                          validator: LoginValidators.phone,
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 20),

                                    /// Password
                                    BlocBuilder<LoginFormCubit, LoginFormState>(
                                      builder: (context, formState) {
                                        final formCubit = context
                                            .read<LoginFormCubit>();
                                        return CustomPasswordField(
                                          validator: LoginValidators.password,
                                          labelText: "Password",
                                          hintText: "Enter your password",
                                          onChanged: formCubit.passwordChanged,
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 40),

                                    /// Login Button
                                    LoginButton(formKey: _formKey),

                                    const SizedBox(height: 30),

                                    /// Signup Row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        const Text(
                                          "Don't have an account?",
                                          style: TextStyle(fontSize: 14),
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  BlocProvider(
                                                    create: (context) =>
                                                        SignupFormCubit(),
                                                    child: SignupPage(),
                                                  ),
                                            ),
                                          ),
                                          child: const Text(
                                            "Register Now",
                                            style: TextStyle(
                                              color: Colors.blue,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),

                                // Bottom Text
                                const Padding(
                                  padding: EdgeInsets.only(bottom: 10),
                                  child: Text(
                                    "--- SECURE MOBIPAY SYSTEM ---",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
