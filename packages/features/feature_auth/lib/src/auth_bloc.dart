import 'package:demo_domain/demo_domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class AuthEvent {
  const AuthEvent();
}

final class AuthSubmitted extends AuthEvent {
  const AuthSubmitted({required this.email, required this.password});
  final String email;
  final String password;
}

enum AuthStatus { idle, submitting, failure, success }

final class AuthState {
  const AuthState({this.status = AuthStatus.idle, this.error, this.profile});
  final AuthStatus status;
  final String? error;
  final DemoProfile? profile;
}

final class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthSubmitted>((event, emit) async {
      if (state.status == AuthStatus.submitting) return;
      emit(const AuthState(status: AuthStatus.submitting));
      try {
        final profile = await _repository.signIn(email: event.email, password: event.password);
        if (!emit.isDone) emit(AuthState(status: AuthStatus.success, profile: profile));
      } on DemoException catch (error) {
        if (!emit.isDone) emit(AuthState(status: AuthStatus.failure, error: error.message));
      }
    });
  }
  final AccountRepository _repository;
}
