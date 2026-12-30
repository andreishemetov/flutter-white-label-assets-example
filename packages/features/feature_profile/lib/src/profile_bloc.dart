import 'package:demo_domain/demo_domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

final class ProfileRequested extends ProfileEvent {
  const ProfileRequested();
}

final class ProfileSaved extends ProfileEvent {
  const ProfileSaved({required this.name, required this.bio});
  final String name;
  final String bio;
}

final class ProfileState {
  const ProfileState({
    this.profile,
    this.loading = true,
    this.saving = false,
    this.error,
    this.revision = 0,
  });
  final DemoProfile? profile;
  final bool loading;
  final bool saving;
  final String? error;
  final int revision;
}

final class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<ProfileRequested>((event, emit) async {
      emit(ProfileState(profile: state.profile, revision: state.revision));
      try {
        final profile = await _repository.loadProfile();
        if (!emit.isDone) {
          emit(ProfileState(profile: profile, loading: false, revision: state.revision));
        }
      } on DemoException catch (e) {
        if (!emit.isDone) {
          emit(
            ProfileState(
              profile: state.profile,
              loading: false,
              error: e.message,
              revision: state.revision,
            ),
          );
        }
      }
    });
    on<ProfileSaved>((event, emit) async {
      if (state.saving) return;
      emit(
        ProfileState(
          profile: state.profile,
          loading: false,
          saving: true,
          revision: state.revision,
        ),
      );
      try {
        final profile = await _repository.saveProfile(name: event.name, bio: event.bio);
        if (!emit.isDone) {
          emit(ProfileState(profile: profile, loading: false, revision: state.revision + 1));
        }
      } on DemoException catch (e) {
        if (!emit.isDone) {
          emit(
            ProfileState(
              profile: state.profile,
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
