import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _refreshTokenKey = 'refreshToken';
  static const String _tokenKey = 'accessToken';
  static const String _roleKey = 'userRole';
  static const String _nameKey = 'userName';
  static const String _verificationStatusKey = 'verificationStatus';
  static const String _rejectionReasonKey = 'rejectionReason';

  Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<void> saveRole(String role) async {
    await _storage.write(key: _roleKey, value: role);
  }

  Future<String?> getRole() async {
    return _storage.read(key: _roleKey);
  }

  Future<void> saveName(String name) async {
    await _storage.write(key: _nameKey, value: name);
  }

  Future<String?> getName() async {
    return _storage.read(key: _nameKey);
  }

  Future<void> saveVerificationStatus(String status) async {
    await _storage.write(key: _verificationStatusKey, value: status);
  }

  Future<String?> getVerificationStatus() async {
    return _storage.read(key: _verificationStatusKey);
  }

  Future<void> saveRejectionReason(String? reason) async {
    if (reason == null || reason.trim().isEmpty) {
      await _storage.delete(key: _rejectionReasonKey);
      return;
    }

    await _storage.write(key: _rejectionReasonKey, value: reason);
  }

  Future<String?> getRejectionReason() async {
    return _storage.read(key: _rejectionReasonKey);
  }

  Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  Future<void> deleteRefreshToken() async {
    await _storage.delete(key: _refreshTokenKey);
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _refreshTokenKey);
    await _storage.delete(key: _roleKey);
    await _storage.delete(key: _nameKey);
    await _storage.delete(key: _verificationStatusKey);
    await _storage.delete(key: _rejectionReasonKey);
  }
}
