import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/features/auth/bloc/auth_bloc.dart';
import 'package:mobi_pay/features/auth/cubit/signup_form_cubit.dart';
import 'package:mobi_pay/features/auth/cubit/signup_form_state.dart';
import 'package:mobi_pay/features/auth/validators/signup_validators.dart';
import 'package:mobi_pay/features/home/screens/home_page.dart';
import 'package:mobi_pay/shared/widgets/custom_image_picker.dart';
import 'package:mobi_pay/shared/widgets/custom_password_field.dart';
import 'package:mobi_pay/shared/widgets/custom_text_form_field.dart';

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Account Created Successfully"),
                duration: Duration(seconds: 1),
              ),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => HomePage()),
            );
          } else if (state is AuthFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: SafeArea(
          child: GestureDetector(
            onTap: FocusScope.of(context).unfocus,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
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
                      "Create Account",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Join the future of digital finance and manage your money securely.",
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 30),

                    /// Profile Image Picker
                    BlocSelector<SignupFormCubit, SignupFormState, File?>(
                      selector: (state) => state.image,
                      builder: (context, image) {
                        return CustomImagePicker(
                          imageFile: image,
                          onImagePicked: (file) {
                            context.read<SignupFormCubit>().imageChanged(file!);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 30),

                    /// Full Name
                    CustomTextFormField(
                      controller: _fullNameController,
                      labelText: "Full Name",
                      hintText: "Nischit Khatri",
                      prefixIcon: Icons.person,
                      keyboardType: TextInputType.name,
                      onChanged: context
                          .read<SignupFormCubit>()
                          .fullNameChanged,
                      validator: SignupValidators.fullName,
                    ),
                    const SizedBox(height: 15),

                    /// Email
                    CustomTextFormField(
                      controller: _emailController,
                      labelText: "Email Address",
                      hintText: "nischit@example.com",
                      prefixIcon: Icons.email,
                      keyboardType: TextInputType.emailAddress,
                      onChanged: context.read<SignupFormCubit>().emailChanged,
                      validator: SignupValidators.email,
                    ),
                    const SizedBox(height: 15),

                    /// Phone
                    CustomTextFormField(
                      controller: _phoneController,
                      labelText: "Phone Number",
                      hintText: "98XXXXXXXX",
                      prefixIcon: Icons.phone,
                      keyboardType: TextInputType.phone,
                      onChanged: context.read<SignupFormCubit>().phoneChanged,
                      validator: SignupValidators.phone,
                    ),
                    const SizedBox(height: 15),

                    /// Password
                    CustomPasswordField(
                      controller: _passwordController,
                      labelText: "Password",
                      hintText: "Min 8 chars, letters, numbers & symbol",
                      onChanged: context
                          .read<SignupFormCubit>()
                          .passwordChanged,
                      validator: SignupValidators.password,
                    ),
                    const SizedBox(height: 15),

                    /// Confirm Password
                    CustomPasswordField(
                      controller: _confirmPasswordController,
                      labelText: "Confirm Password",
                      hintText: "Re-enter your password",
                      onChanged: context
                          .read<SignupFormCubit>()
                          .confirmPasswordChanged,
                      validator: (value) {
                        final password = context
                            .read<SignupFormCubit>()
                            .state
                            .password;
                        return SignupValidators.confirmPassword(
                          value,
                          password,
                        );
                      },
                    ),
                    const SizedBox(height: 15),

                    /// Pin Number
                    CustomPasswordField(
                      controller: _pinController,
                      labelText: "PIN Number",
                      hintText: "Enter 4-digit PIN",
                      onChanged: context.read<SignupFormCubit>().pinChanged,
                      validator: SignupValidators.pin,
                    ),
                    const SizedBox(height: 25),

                    /// Register Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                        ),
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            final user = await context
                                .read<SignupFormCubit>()
                                .submitForm();
                            context.read<AuthBloc>().add(
                              SignupRequested(user: user),
                            );
                          }
                        },
                        child: const Text(
                          "Register Now",
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),

                    /// Bottom Text
                    const Text(
                      "--- SECURE MOBIPAY SYSTEM ---",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
