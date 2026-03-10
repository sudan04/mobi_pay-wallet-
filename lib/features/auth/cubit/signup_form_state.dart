import 'dart:io';
import 'package:equatable/equatable.dart';

class SignupFormState extends Equatable {
  final File? image;
  final String fullName;
  final String email;
  final String phone;
  final String password;
  final String confirmPassword;
  final String pin; 

  const SignupFormState({
    this.image,
    this.fullName = '',
    this.email = '',
    this.phone = '',
    this.password = '',
    this.confirmPassword = '',
    this.pin = '',
  });

  SignupFormState copyWith({
    File? image,
    String? fullName,
    String? email,
    String? phone,
    String? password,
    String? confirmPassword,
    String? pin,
  }) {
    return SignupFormState(
      image: image ?? this.image,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      password: password ?? this.password,
      confirmPassword: confirmPassword ?? this.confirmPassword,
      pin: pin ?? this.pin,
    );
  }

  @override
  List<Object?> get props => [
        fullName,
        email,
        phone,
        password,
        confirmPassword,
        pin,
      ];
}
