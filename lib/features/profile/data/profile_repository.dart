import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/profile_model.dart';

class ProfileRepository {
  final _db = Supabase.instance.client;

  Future<ProfileModel?> fetchCurrentUserProfile() async {
    final user = _db.auth.currentUser;
    if (user == null) return null;
    final resp = await _db
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();
    if (resp == null) return null;
    return ProfileModel.fromMap(resp);
  }

  Future<void> updateProfile(ProfileModel profile) async {
    await _db
        .from('profiles')
        .update(profile.toUpdateMap())
        .eq('id', profile.id);
  }
}
