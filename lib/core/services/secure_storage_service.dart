import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SecureStorageService {
  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _userIdKey = 'user_id';

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true,
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  // Fallback to SharedPreferences if secure storage fails
  static Future<void> _writeToFallback(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fallback_$key', value);
  }

  static Future<String?> _readFromFallback(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('fallback_$key');
  }

  static Future<void> _deleteFromFallback(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('fallback_$key');
  }

  // Store session tokens
  static Future<void> storeSession({
    required String accessToken,
    required String refreshToken,
    required String userId,
  }) async {
    try {
      await Future.wait([
        _storage.write(key: _accessTokenKey, value: accessToken),
        _storage.write(key: _refreshTokenKey, value: refreshToken),
        _storage.write(key: _userIdKey, value: userId),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('SecureStorage failed, using SharedPreferences fallback: $e');
      }
      // Fallback to SharedPreferences
      await Future.wait([
        _writeToFallback(_accessTokenKey, accessToken),
        _writeToFallback(_refreshTokenKey, refreshToken),
        _writeToFallback(_userIdKey, userId),
      ]);
    }
  }

  // Get stored session tokens
  static Future<Map<String, String?>> getSession() async {
    try {
      final results = await Future.wait([
        _storage.read(key: _accessTokenKey),
        _storage.read(key: _refreshTokenKey),
        _storage.read(key: _userIdKey),
      ]);

      return {
        'accessToken': results[0],
        'refreshToken': results[1],
        'userId': results[2],
      };
    } catch (e) {
      if (kDebugMode) {
        print('SecureStorage failed, using SharedPreferences fallback: $e');
      }
      // Fallback to SharedPreferences
      final results = await Future.wait([
        _readFromFallback(_accessTokenKey),
        _readFromFallback(_refreshTokenKey),
        _readFromFallback(_userIdKey),
      ]);

      return {
        'accessToken': results[0],
        'refreshToken': results[1],
        'userId': results[2],
      };
    }
  }

  // Clear all stored session data
  static Future<void> clearSession() async {
    try {
      await Future.wait([
        _storage.delete(key: _accessTokenKey),
        _storage.delete(key: _refreshTokenKey),
        _storage.delete(key: _userIdKey),
      ]);
    } catch (e) {
      if (kDebugMode) {
        print('SecureStorage failed, using SharedPreferences fallback: $e');
      }
      // Fallback to SharedPreferences
      await Future.wait([
        _deleteFromFallback(_accessTokenKey),
        _deleteFromFallback(_refreshTokenKey),
        _deleteFromFallback(_userIdKey),
      ]);
    }
  }

  // Check if session exists
  static Future<bool> hasSession() async {
    try {
      final accessToken = await _storage.read(key: _accessTokenKey);
      return accessToken != null && accessToken.isNotEmpty;
    } catch (e) {
      if (kDebugMode) {
        print('SecureStorage failed, using SharedPreferences fallback: $e');
      }
      // Fallback to SharedPreferences
      final accessToken = await _readFromFallback(_accessTokenKey);
      return accessToken != null && accessToken.isNotEmpty;
    }
  }
}
