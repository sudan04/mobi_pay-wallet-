import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/model/user.dart';
import 'signup_form_state.dart';

class SignupFormCubit extends Cubit<SignupFormState> {
  SignupFormCubit() : super(const SignupFormState());

  void fullNameChanged(String value) {
    emit(state.copyWith(fullName: value));
  }

  void emailChanged(String value) {
    emit(state.copyWith(email: value));
  }

  void phoneChanged(String value) {
    emit(state.copyWith(phone: value));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value));
  }

  void confirmPasswordChanged(String value) {
    emit(state.copyWith(confirmPassword: value));
  }

  void pinChanged(String value) {
    emit(state.copyWith(pin: value));
  }

  void imageChanged(File file) {
    emit(state.copyWith(image: file));
  }

  Future<User> submitForm() async {
    final user = User(
      userName: state.fullName,
      email: state.email,
      phoneNumber: state.phone,
      password: state.password,
      pin: state.pin,
      profile: state.image?.path,
    );

    return user;
  }
}
