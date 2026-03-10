part of 'auth_bloc.dart';

@immutable
sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class LoginRequested extends AuthEvent {
  final String phone;
  final String password;

  const LoginRequested({required this.phone, required this.password});

  @override
  List<Object?> get props => [phone, password];
}

class LogoutRequested extends AuthEvent {}

class SignupRequested extends AuthEvent {
  final User user;

  const SignupRequested({required this.user});

  @override
  List<Object?> get props => [user];
}

class AppStarted extends AuthEvent {}
