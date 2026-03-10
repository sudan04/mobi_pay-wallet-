import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/features/auth/bloc/auth_bloc.dart';
import 'package:mobi_pay/features/auth/cubit/login_form_cubit.dart';
import 'package:mobi_pay/shared/widgets/bloc_builder_2.dart';

/// Reusable Login Button
class LoginButton extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final String label;
  final Color backgroundColor;

  const LoginButton({
    super.key,
    required this.formKey,
    this.label = "Login",
    this.backgroundColor = Colors.blue,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder2<AuthBloc, AuthState, LoginFormCubit, LoginFormState>(
      builder: (context, authState, formState) {
        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: backgroundColor),
            onPressed: authState is AuthLoading
                ? null
                : () {
                    if (formKey.currentState!.validate()) {
                      context.read<AuthBloc>().add(
                        LoginRequested(
                          phone: formState.phone,
                          password: formState.password,
                        ),
                      );
                    }
                  },
            child: authState is AuthLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : Text(
                    label,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
          ),
        );
      },
    );
  }
}
