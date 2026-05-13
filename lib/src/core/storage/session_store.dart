import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../data/models.dart';

class SessionStore {
  SessionStore({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  static const _tokenKey = 'voucherhub.access_token';
  static const _expiresAtKey = 'voucherhub.expires_at';
  static const _userKey = 'voucherhub.user';
  static const _onboardingSeenKey = 'voucherhub.onboarding_seen';

  final FlutterSecureStorage _storage;

  Future<void> save(AuthSession session) async {
    await _storage.write(key: _tokenKey, value: session.accessToken);
    await _storage.write(
      key: _expiresAtKey,
      value: session.expiresAtUtc.toIso8601String(),
    );
    await _storage.write(
      key: _userKey,
      value: jsonEncode(session.user.toJson()),
    );
  }

  Future<AuthSession?> read() async {
    final token = await _storage.read(key: _tokenKey);
    final expiresAt = await _storage.read(key: _expiresAtKey);
    final userJson = await _storage.read(key: _userKey);

    if (token == null ||
        token.isEmpty ||
        expiresAt == null ||
        userJson == null) {
      return null;
    }

    final parsedExpiry = DateTime.tryParse(expiresAt);
    if (parsedExpiry == null) return null;

    final decodedUser = jsonDecode(userJson);
    if (decodedUser is! Map) return null;

    return AuthSession(
      accessToken: token,
      expiresAtUtc: parsedExpiry,
      user: AppUser.fromJson(Map<String, dynamic>.from(decodedUser)),
    );
  }

  Future<String?> readAccessToken() => _storage.read(key: _tokenKey);

  Future<bool> hasSeenOnboarding() async {
    return await _storage.read(key: _onboardingSeenKey) == 'true';
  }

  Future<void> markOnboardingSeen() {
    return _storage.write(key: _onboardingSeenKey, value: 'true');
  }

  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _expiresAtKey),
      _storage.delete(key: _userKey),
    ]);
  }
}
