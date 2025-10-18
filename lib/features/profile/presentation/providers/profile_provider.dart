import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/data/profile_model.dart';
import '../../data/profile_repository.dart';

class ProfileState {
  final ProfileModel? profile;
  final bool loading;
  final bool editing;
  final String? error;

  const ProfileState({
    this.profile,
    this.loading = false,
    this.editing = false,
    this.error,
  });

  ProfileState copyWith({
    ProfileModel? profile,
    bool? loading,
    bool? editing,
    String? error,
  }) => ProfileState(
    profile: profile ?? this.profile,
    loading: loading ?? this.loading,
    editing: editing ?? this.editing,
    error: error,
  );
}

class ProfileController extends Notifier<ProfileState> {
  final repo = ProfileRepository();

  @override
  ProfileState build() => const ProfileState(loading: true);

  Future<void> load() async {
    state = state.copyWith(loading: true, error: null);
    try {
      final p = await repo.fetchCurrentUserProfile();
      state = state.copyWith(profile: p, loading: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }

  void toggleEditing() {
    state = state.copyWith(editing: !state.editing);
  }

  void updateLocal(ProfileModel updated) {
    state = state.copyWith(profile: updated);
  }

  Future<void> save() async {
    final p = state.profile;
    if (p == null) return;
    state = state.copyWith(loading: true);
    try {
      await repo.updateProfile(p);
      state = state.copyWith(loading: false, editing: false);
    } catch (e) {
      state = state.copyWith(loading: false, error: e.toString());
    }
  }
}

final profileProvider = NotifierProvider<ProfileController, ProfileState>(
  ProfileController.new,
);
