import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobi_pay/dto/login_request.dart';
import 'package:mobi_pay/features/auth/repository/auth_repository.dart';
import 'package:mobi_pay/model/user.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository authRepository;

  AuthBloc(this.authRepository) : super(AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<LogoutRequested>(_onLogoutRequested);
    on<SignupRequested>(_onSignupRequested);
    on<AppStarted>(_onAppStarted);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      await Future.delayed(const Duration(seconds: 1), () {
        return authRepository.signin(
          LoginRequest(phoneNumber: event.phone, password: event.password),
        );
      });

      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onSignupRequested(
    SignupRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      final User user = event.user;

      // Business rule validation
      if (user.profile == null || user.profile!.isEmpty) {
        emit(const AuthFailure("Profile image is required"));
        return;
      }

      await Future.delayed(const Duration(seconds: 2), () {
        return authRepository.signup(user);
      });

      emit(AuthSuccess());
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());

    try {
      authRepository.tokenStorage.removeToken();
      await Future.delayed(const Duration(seconds: 2), () {
        return emit(AuthInitial());
      });
    } catch (e) {
      emit(AuthFailure(e.toString()));
    }
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
    try {
      final token = await authRepository.tokenStorage.getToken();

      if (token == null) {
        emit(AuthInitial());
        return;
      }

      final isExpired = await authRepository.tokenStorage.isTokenExpired();

      if (isExpired) {
        await authRepository.tokenStorage.removeToken();
        emit(const AuthSessionExpired("Session expired. Please login again."));
      } else {
        emit(AuthSuccess());
      }
    } catch (e) {
      emit(AuthFailure("An unexpected error occurred"));
    }
  }
}
