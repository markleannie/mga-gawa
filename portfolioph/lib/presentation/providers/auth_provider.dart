import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:portfolioph/core/constants/app_constants.dart';
import 'package:portfolioph/core/exceptions/auth_exception.dart';
import 'package:portfolioph/data/models/user_model.dart';
import 'package:portfolioph/data/repositories/user_repository.dart';
import 'package:portfolioph/data/services/auth_service.dart';
import 'package:portfolioph/data/services/account_session.dart';
import 'package:portfolioph/data/services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final UserRepository _userRepository;
  final FlutterSecureStorage storage;
  UserModel? _currentUser;
  bool _isLoading = false;
  bool _loggingOut = false;
  bool _sessionInvalidated = false;
  bool _needsProfileSetup = false;
  String? _errorMessage;
  int _operation = 0;
  int _pendingAuth = 0;
  bool _disposed = false;
  AuthProvider({
    AuthService? authService,
    UserRepository? userRepository,
    FlutterSecureStorage? storage,
  }) : _authService = authService ?? AuthService(),
       _userRepository = userRepository ?? UserRepository(),
       storage = storage ?? const FlutterSecureStorage() {
    _authService.api.onUnauthorized = () =>
        unawaited(logout(revoke: false).catchError((_) {}));
  }
  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get needsProfileSetup => _needsProfileSetup;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get sessionGeneration => AccountSession.instance.generation;
  Future<bool> _establish(UserModel user, int operation) async {
    await storage.write(
      key: 'account_session',
      value: jsonEncode({
        'id': user.id,
        'expires': DateTime.now()
            .add(const Duration(days: 30))
            .toIso8601String(),
      }),
    );
    if (operation != _operation || _disposed) {
      try {
        await storage.delete(key: 'account_session');
        await _authService.api.clearToken();
      } catch (_) {}
      return false;
    }
    _sessionInvalidated = false;
    AccountSession.instance.establish(user.id);
    _currentUser = user;
    notifyListeners();
    return true;
  }

  Future<bool> _run(
    Future<UserModel> Function() action, {
    bool profileSetup = false,
  }) async {
    if (_isLoading || _loggingOut || _pendingAuth > 0) {
      return false;
    }
    final operation = ++_operation;
    _pendingAuth++;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final user = await action();
      if (operation != _operation) {
        if (_currentUser == null) {
          await _authService.api.clearToken();
        }
        return false;
      }
      _needsProfileSetup = profileSetup;
      return await _establish(user, operation);
    } catch (e) {
      if (operation == _operation) {
        _errorMessage = e is AuthException
            ? e.message
            : e is ApiException
            ? e.message
            : 'Unable to sign in. Please try again.';
      }
      return false;
    } finally {
      _pendingAuth--;
      _isLoading = _pendingAuth > 0;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) => _run(
    () => _authService.register(
      username: username,
      email: email,
      password: password,
      fullName: fullName,
    ),
    profileSetup: true,
  );
  Future<bool> login({required String email, required String password}) =>
      _run(() => _authService.login(email: email, password: password));
  Future<bool> linkAccount({
    required String email,
    required String localPassword,
    required String serverPassword,
    bool createServerAccount = false,
  }) => _run(
    () => _authService.linkAccount(
      email: email,
      localPassword: localPassword,
      serverPassword: serverPassword,
      createServerAccount: createServerAccount,
    ),
  );
  Future<bool> resetPassword({
    required String email,
    required String newPassword,
    String? recoveryToken,
  }) async {
    try {
      await _authService.resetPassword(
        email: email,
        newPassword: newPassword,
        recoveryToken: recoveryToken,
      );
      return true;
    } catch (e) {
      _errorMessage = e is AuthException
          ? e.message
          : e is ApiException
          ? e.message
          : 'Recovery failed. Please try again.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _currentUser;
    if (user == null) {
      return false;
    }
    try {
      await _authService.changePassword(
        user: user,
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      await logout(revoke: false);
      return true;
    } catch (e) {
      _errorMessage = e is AuthException
          ? e.message
          : e is ApiException
          ? e.message
          : 'Password change failed.';
      notifyListeners();
      return false;
    }
  }

  Future<void> logout({bool revoke = true}) async {
    if (_loggingOut) {
      return;
    }
    _loggingOut = true;
    _sessionInvalidated = true;
    _operation++;
    AccountSession.instance.establish(null);
    _currentUser = null;
    _needsProfileSetup = false;
    _isLoading = _pendingAuth > 0;
    _errorMessage = null;
    notifyListeners();
    final remoteLogout =
        revoke && _authService.api.configured && _authService.api.hasToken
        ? _authService.api
              .request('POST', 'auth/logout')
              .catchError((_) => <String, dynamic>{})
        : null;
    try {
      await _authService.api.clearToken();
      await storage.delete(key: 'account_session');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.prefUserId);
    } finally {
      _loggingOut = false;
    }
    if (remoteLogout != null) {
      unawaited(remoteLogout.catchError((_) => <String, dynamic>{}));
    }
  }

  Future<bool> restoreSession() async {
    if (_loggingOut || _sessionInvalidated || _pendingAuth > 0) {
      return false;
    }
    final operation = ++_operation;
    try {
      // Unprotected legacy preferences are not sufficient to restore identity.
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.prefUserId);
      final raw = await storage.read(key: 'account_session');
      if (raw == null) {
        return false;
      }
      final saved = jsonDecode(raw) as Map<String, dynamic>;
      if (DateTime.parse(saved['expires'] as String).isBefore(DateTime.now())) {
        await logout(revoke: false);
        return false;
      }
      var user = await _userRepository.findById(saved['id'] as int);
      if (user == null || operation != _operation) {
        return false;
      }
      if (!await _authService.offlineLeaseValid(user)) {
        await logout(revoke: false);
        return false;
      }
      await _authService.api.restoreToken();
      if (_authService.api.configured && _authService.api.hasToken) {
        try {
          user = await _authService.validateSession(user);
        } on ApiException catch (e) {
          if (operation != _operation) return false;
          if (e.status != 0) {
            await logout(revoke: false);
            return false;
          }
        }
      }
      if (operation != _operation) return false;
      if (user == null) {
        return false;
      }
      AccountSession.instance.establish(user.id);
      _currentUser = user;
      notifyListeners();
      return true;
    } catch (_) {
      await logout(revoke: false);
      return false;
    }
  }

  void updateCurrentUser(UserModel updated) {
    AccountSession.instance.requireUser(updated.id);
    _currentUser = updated;
    _needsProfileSetup = false;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _operation++;
    _authService.api.onUnauthorized = null;
    super.dispose();
  }
}
