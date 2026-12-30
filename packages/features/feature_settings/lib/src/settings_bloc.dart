import 'package:demo_domain/demo_domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class SettingsEvent {
  const SettingsEvent();
}

final class SettingsRequested extends SettingsEvent {
  const SettingsRequested();
}

final class SettingsChanged extends SettingsEvent {
  const SettingsChanged(this.preferences);
  final DemoPreferences preferences;
}

final class SettingsSaved extends SettingsEvent {
  const SettingsSaved();
}

final class SettingsState {
  const SettingsState({
    this.preferences = const DemoPreferences(),
    this.loading = true,
    this.saving = false,
    this.saved = false,
    this.error,
    this.revision = 0,
  });
  final DemoPreferences preferences;
  final bool loading;
  final bool saving;
  final bool saved;
  final String? error;
  final int revision;
}

final class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  SettingsBloc(this._repository) : super(const SettingsState()) {
    on<SettingsRequested>((event, emit) async {
      try {
        final preferences = await _repository.loadPreferences();
        if (!emit.isDone) emit(SettingsState(preferences: preferences, loading: false));
      } on DemoException catch (e) {
        if (!emit.isDone) emit(SettingsState(loading: false, error: e.message));
      }
    });
    on<SettingsChanged>((event, emit) {
      if (!state.saving) {
        emit(
          SettingsState(preferences: event.preferences, loading: false, revision: state.revision),
        );
      }
    });
    on<SettingsSaved>((event, emit) async {
      if (state.saving) return;
      emit(
        SettingsState(
          preferences: state.preferences,
          loading: false,
          saving: true,
          revision: state.revision,
        ),
      );
      try {
        final preferences = await _repository.savePreferences(state.preferences);
        if (!emit.isDone) {
          emit(
            SettingsState(
              preferences: preferences,
              loading: false,
              saved: true,
              revision: state.revision + 1,
            ),
          );
        }
      } on DemoException catch (e) {
        if (!emit.isDone) {
          emit(
            SettingsState(
              preferences: state.preferences,
              loading: false,
              error: e.message,
              revision: state.revision,
            ),
          );
        }
      }
    });
  }
  final AccountRepository _repository;
}
