part of 'login_form_cubit.dart';

class LoginFormState {
  final String phone;
  final String password;

  LoginFormState({
    this.phone = '',
    this.password = '',
  });

  LoginFormState copyWith({String? phone, String? password, bool? rememberMe}) {
    return LoginFormState(
      phone: phone ?? this.phone,
      password: password ?? this.password,
    );
  }

  bool get isValid => phone.isNotEmpty && password.length >= 6;
}
