import 'package:uuid/uuid.dart';

import '../../../core/storage/local_storage.dart';
import '../models/user_account.dart';

/// Auth service interface. The default implementation stores the account
/// locally for offline-first flow; a cloud implementation (Firebase Auth,
/// Supabase, or a custom backend) can be swapped in without touching the UI.
abstract class AuthService {
  Future<UserAccount?> currentUser();
  Future<UserAccount> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  });
  Future<UserAccount> login({required String email, required String password});
  Future<void> logout();
}

class LocalAuthService implements AuthService {
  LocalAuthService(this._storage);
  final LocalStorage _storage;
  static const _key = 'user_account';
  static const _uuid = Uuid();

  @override
  Future<UserAccount?> currentUser() async {
    final raw = _storage.getString(_key);
    if (raw == null) return null;
    return UserAccount.decode(raw);
  }

  @override
  Future<UserAccount> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    _validate(name: name, email: email, phone: phone, password: password);
    final account = UserAccount(
      id: _uuid.v4(),
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      createdAt: DateTime.now(),
    );
    await _storage.setString(_key, account.encode());
    return account;
  }

  @override
  Future<UserAccount> login({
    required String email,
    required String password,
  }) async {
    final raw = _storage.getString(_key);
    if (raw == null) {
      throw const AuthException('No account found. Please sign up first.');
    }
    final account = UserAccount.decode(raw);
    if (account.email != email.trim().toLowerCase()) {
      throw const AuthException('Email does not match our records.');
    }
    // Password validation is a placeholder for the offline build. When a
    // backend is wired in, delegate to it.
    return account;
  }

  @override
  Future<void> logout() async {
    await _storage.remove(_key);
  }

  void _validate({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) {
    if (name.trim().length < 2) {
      throw const AuthException('Please enter your full name.');
    }
    final emailRe = RegExp(r'^[\w.\-+]+@[\w\-]+\.[\w\-.]+$');
    if (!emailRe.hasMatch(email.trim())) {
      throw const AuthException('Please enter a valid email.');
    }
    final phoneDigits = phone.replaceAll(RegExp(r'\D'), '');
    if (phoneDigits.length < 7) {
      throw const AuthException('Please enter a valid phone number.');
    }
    if (password.length < 6) {
      throw const AuthException('Password must be at least 6 characters.');
    }
  }
}

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}
