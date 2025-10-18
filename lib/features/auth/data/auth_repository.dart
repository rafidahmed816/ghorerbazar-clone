import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/services/secure_storage_service.dart';
import '../domain/user_model.dart';

class AuthRepository {
  final _client = Supabase.instance.client;

  /// Sign up with email & password and create profile row
  Future<AuthResponse?> signUpWithEmail({
    required String email,
    required String password,
    required AppUser user,
  }) async {
    final res = await _client.auth.signUp(email: email, password: password);

    // If sign-up succeeded and user exists, create profile row
    final supabaseUser = res.user;
    if (supabaseUser != null) {
      final profileMap = user.toMap(idOverride: supabaseUser.id);
      // insert profile (ignore errors if exists)
      await _client.from('profiles').insert(profileMap);

      // Store session if available
      final session = res.session;
      if (session != null) {
        await SecureStorageService.storeSession(
          accessToken: session.accessToken,
          refreshToken: session.refreshToken ?? '',
          userId: supabaseUser.id,
        );
      }
    }

    return res;
  }

  /// Sign in with email & password
  Future<AuthResponse?> signInWithPassword({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );

    // Store session if login successful
    final session = res.session;
    final user = res.user;
    if (session != null && user != null) {
      await SecureStorageService.storeSession(
        accessToken: session.accessToken,
        refreshToken: session.refreshToken ?? '',
        userId: user.id,
      );
    }

    return res;
  }

  /// Sign out
  Future<void> signOut() async {
    await _client.auth.signOut();
    await SecureStorageService.clearSession();
  }

  /// send reset password email
  Future<void> resetPasswordForEmail(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  /// Get profile by user id
  Future<Map<String, dynamic>?> getProfile(String userId) async {
    final resp = await _client
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();
    return resp;
  }

  /// Restore session from secure storage
  Future<bool> restoreSession() async {
    try {
      final sessionData = await SecureStorageService.getSession();
      final accessToken = sessionData['accessToken'];
      final refreshToken = sessionData['refreshToken'];

      if ((accessToken ?? '').isNotEmpty || (refreshToken ?? '').isNotEmpty) {
        try {
          // Prefer refresh token if available
          if ((refreshToken ?? '').isNotEmpty) {
            final response = await _client.auth.refreshSession();
            return response.session != null;
          }
          // Fallback: try access token setSession if supported
          final response = await _client.auth.setSession(accessToken!);
          return response.session != null;
        } catch (_) {
          return false;
        }
      }
      return false;
    } catch (e) {
      // If session restore fails, clear stored data
      await SecureStorageService.clearSession();
      return false;
    }
  }

  /// Check if user is currently authenticated
  bool get isAuthenticated => _client.auth.currentSession != null;
}
