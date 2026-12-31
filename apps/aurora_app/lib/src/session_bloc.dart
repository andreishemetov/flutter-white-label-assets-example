import 'package:demo_domain/demo_domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class SessionEvent {
  const SessionEvent();
}

final class SessionStarted extends SessionEvent {
  const SessionStarted(this.profile);
  final DemoProfile profile;
}

final class SessionEnded extends SessionEvent {
  const SessionEnded();
}

final class AppearanceChanged extends SessionEvent {
  const AppearanceChanged(this.darkMode);
  final bool darkMode;
}

final class SessionState {
  const SessionState({this.profile, this.darkMode = false});
  final DemoProfile? profile;
  final bool darkMode;
}

final class SessionBloc extends Bloc<SessionEvent, SessionState> {
  SessionBloc(this._repository) : super(const SessionState()) {
    on<SessionStarted>(
      (event, emit) => emit(SessionState(profile: event.profile, darkMode: state.darkMode)),
    );
    on<SessionEnded>((event, emit) async {
      await _repository.signOut();
      if (!emit.isDone) emit(SessionState(darkMode: state.darkMode));
    });
    on<AppearanceChanged>(
      (event, emit) => emit(SessionState(profile: state.profile, darkMode: event.darkMode)),
    );
  }
  final AccountRepository _repository;
}
