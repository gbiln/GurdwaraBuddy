import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_storage.dart';
import '../models/user_account.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return LocalAuthService(LocalStorage.instance);
});

class AuthState {
  const AuthState({this.user, this.loading = false, this.error});
  final UserAccount? user;
  final bool loading;
  final String? error;

  bool get isAuthenticated => user != null;

  AuthState copyWith({UserAccount? user, bool? loading, String? error, bool clearError = false}) {
    return AuthState(
      user: user ?? this.user,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class AuthController extends Notifier<AuthState> {
  late final AuthService _service;

  @override
  AuthState build() {
    _service = ref.read(authServiceProvider);
    _bootstrap();
    return const AuthState();
  }

  Future<void> _bootstrap() async {
    final u = await _service.currentUser();
    if (u != null) state = state.copyWith(user: u);
  }

  Future<void> signUp({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final u = await _service.signUp(
        name: name,
        email: email,
        phone: phone,
        password: password,
      );
      state = AuthState(user: u);
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    }
  }

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final u = await _service.login(email: email, password: password);
      state = AuthState(user: u);
    } on AuthException catch (e) {
      state = state.copyWith(loading: false, error: e.message);
    }
  }

  Future<void> logout() async {
    await _service.logout();
    state = const AuthState();
  }
}

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);
