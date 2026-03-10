import 'package:flutter_bloc/flutter_bloc.dart';

part 'login_form_state.dart';

class LoginFormCubit extends Cubit<LoginFormState> {
  LoginFormCubit() : super(LoginFormState());

  void emailChanged(String value) {
    emit(state.copyWith(phone: value));
  }

  void passwordChanged(String value) {
    emit(state.copyWith(password: value));
  }
}
