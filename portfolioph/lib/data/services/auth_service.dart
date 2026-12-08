import 'package:flutter/foundation.dart';
import 'package:portfolioph/core/exceptions/auth_exception.dart';
import 'package:portfolioph/core/utils/helpers.dart';
import 'package:portfolioph/data/models/user_model.dart';
import 'package:portfolioph/data/repositories/user_repository.dart';
import 'package:portfolioph/data/datasources/local/database_service.dart';
import 'account_session.dart';
import 'api_service.dart';
import 'password_hasher.dart';

class AuthService {
  final UserRepository _userRepository;
  final ApiService api;
  final PasswordHasher hasher;
  final DatabaseService database;
  AuthService({
    UserRepository? userRepository,
    ApiService? api,
    PasswordHasher? hasher,
    DatabaseService? database,
  }) : _userRepository = userRepository ?? UserRepository(),
       api = api ?? ApiService.instance,
       hasher = hasher ?? const PasswordHasher(),
       database = database ?? DatabaseService();
  static const localDemo = bool.fromEnvironment('ENABLE_LOCAL_DEMO');
  void _validate(String password) {
    if (password.length < 8 || password.length > 128) {
      throw const AuthException('Use a password with 8 to 128 characters.');
    }
  }

  Future<UserModel> register({
    required String username,
    required String email,
    required String password,
    String? fullName,
  }) async {
    _validate(password);
    if (username.trim().isEmpty || !email.contains('@')) {
      throw const AuthException('Enter a username and a valid email.');
    }
    if (await _userRepository.findByEmail(email) != null ||
        await _userRepository.findByUsername(username) != null) {
      throw const AuthException(
        'An account already uses these details. Sign in or link your existing account.',
      );
    }
    Map<String, dynamic>? remote;
    if (api.configured) {
      remote = await api.request(
        'POST',
        'auth/register',
        authenticated: false,
        body: {
          'name': fullName ?? username,
          'email': email.trim().toLowerCase(),
          'password': password,
          'password_confirmation': password,
        },
      );
    } else if (kReleaseMode || !localDemo) {
      throw const AuthException(
        'Configure the server to register. Local demo registration requires an explicit debug configuration.',
      );
    }
    final now = AppHelpers.nowIso();
    var user = UserModel(
      username: username.trim(),
      email: email.trim().toLowerCase(),
      role: remote?['user']['role'] as String? ?? 'student',
      passwordHash: await hasher.hash(password),
      fullName: fullName,
      createdAt: now,
      updatedAt: now,
    );
    user = user.copyWith(id: await _userRepository.insert(user));
    if (remote != null) {
      await _link(user, remote);
    }
    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final local = await _userRepository.findByEmail(email);
    if (api.configured) {
      try {
        final remote = await api.request(
          'POST',
          'auth/login',
          authenticated: false,
          body: {'email': email.trim().toLowerCase(), 'password': password},
        );
        final db = await database.getDatabase();
        final links = await db.query(
          'account_links',
          where: 'server_origin = ? AND server_user_id = ?',
          whereArgs: [api.baseUrl, remote['user']['id']],
        );
        UserModel user;
        if (links.isNotEmpty) {
          user = (await _userRepository.findById(
            links.first['user_id'] as int,
          ))!;
          user = user.copyWith(
            passwordHash: await hasher.hash(password),
            role: remote['user']['role'] as String,
          );
          await _userRepository.update(user);
        } else {
          if (local != null) {
            throw const AuthException(
              'Verify and link your existing local account before using this server account.',
            );
          }
          final now = AppHelpers.nowIso();
          user = UserModel(
            username: 'server_${remote['user']['id']}_${now.hashCode.abs()}',
            email: email.trim().toLowerCase(),
            role: remote['user']['role'] as String,
            passwordHash: await hasher.hash(password),
            fullName: remote['user']['name'] as String?,
            createdAt: now,
            updatedAt: now,
          );
          user = user.copyWith(id: await _userRepository.insert(user));
        }
        await _link(user, remote);
        return user;
      } on ApiException catch (e) {
        if (!e.transient || e.status != 0) {
          rethrow;
        }
      }
    }
    if (local == null || !await hasher.verify(password, local.passwordHash)) {
      throw const AuthException('Invalid email or password.');
    }
    var user = local;
    final localLinks = await (await database.getDatabase()).query(
      'account_links',
      where: 'user_id=?',
      whereArgs: [user.id],
    );
    if (localLinks.isEmpty && user.role != 'student' && user.role != 'user') {
      user = user.copyWith(role: 'student');
      await _userRepository.update(user);
    }
    if (hasher.isLegacy(user.passwordHash)) {
      user = user.copyWith(passwordHash: await hasher.hash(password));
      await _userRepository.update(user);
    }
    // Credentials are retained only for already-linked accounts on this origin.
    final links = await (await database.getDatabase()).query(
      'account_links',
      where: 'user_id = ? AND server_origin = ?',
      whereArgs: [user.id, api.baseUrl],
    );
    if (links.isEmpty) {
      await api.clearToken();
    } else {
      if (!await offlineLeaseValid(user)) {
        throw const AuthException(
          'Connect to the server to verify this account again.',
        );
      }
      await api.restoreToken();
    }
    return user;
  }

  Future<void> _link(UserModel user, Map<String, dynamic> remote) async {
    final db = await database.getDatabase();
    await db.transaction((txn) async {
      final local = await txn.query(
        'account_links',
        where: 'user_id=?',
        whereArgs: [user.id],
      );
      if (local.isNotEmpty &&
          (local.single['server_origin'] != api.baseUrl ||
              local.single['server_user_id'] != remote['user']['id'])) {
        throw const AuthException(
          'This account is already linked. Migrate it explicitly before changing servers.',
        );
      }
      final remoteLinks = await txn.query(
        'account_links',
        where: 'server_origin=? AND server_user_id=?',
        whereArgs: [api.baseUrl, remote['user']['id']],
      );
      if (remoteLinks.isNotEmpty && remoteLinks.single['user_id'] != user.id) {
        throw const AuthException(
          'This server account is linked to another local account.',
        );
      }
      if (local.isEmpty) {
        await txn.insert('account_links', {
          'user_id': user.id,
          'server_origin': api.baseUrl,
          'server_user_id': remote['user']['id'],
        });
      }
    });
    await api.setToken(remote['token'] as String);
    await api.storage.write(
      key: 'server_lease:${api.baseUrl}:${user.id}',
      value: DateTime.now().add(const Duration(days: 30)).toIso8601String(),
    );
  }

  /// Linking requires explicit proof of both the local and server credentials.
  Future<UserModel> linkAccount({
    required String email,
    required String localPassword,
    required String serverPassword,
    bool createServerAccount = false,
  }) async {
    final user = await _userRepository.findByEmail(email);
    if (user == null ||
        !await hasher.verify(localPassword, user.passwordHash)) {
      throw const AuthException('Invalid local credentials.');
    }
    _validate(serverPassword);
    final remote = await api.request(
      'POST',
      createServerAccount ? 'auth/register' : 'auth/login',
      authenticated: false,
      body: {
        'email': email.trim().toLowerCase(),
        'password': serverPassword,
        if (createServerAccount) 'name': user.fullName ?? user.username,
        if (createServerAccount) 'password_confirmation': serverPassword,
      },
    );
    final db = await database.getDatabase();
    final links = await db.query(
      'account_links',
      where: 'server_origin = ? AND server_user_id = ?',
      whereArgs: [api.baseUrl, remote['user']['id']],
    );
    if (links.isNotEmpty && links.first['user_id'] != user.id) {
      throw const AuthException(
        'This server account is already linked to another local account.',
      );
    }
    final updated = user.copyWith(
      passwordHash: await hasher.hash(serverPassword),
      role: remote['user']['role'] as String,
    );
    await _link(updated, remote);
    await _userRepository.update(updated);
    return updated;
  }

  Future<bool> offlineLeaseValid(UserModel user) async {
    final links = await (await database.getDatabase()).query(
      'account_links',
      where: 'user_id=?',
      whereArgs: [user.id],
    );
    if (links.isEmpty) {
      return true;
    }
    if (links.single['server_origin'] != api.baseUrl) {
      return false;
    }
    final expiry = await api.storage.read(
      key: 'server_lease:${api.baseUrl}:${user.id}',
    );
    return expiry != null &&
        (DateTime.tryParse(expiry)?.isAfter(DateTime.now()) ?? false);
  }

  Future<UserModel> validateSession(UserModel user) async {
    final response = await api.request('GET', 'users/me');
    final links = await (await database.getDatabase()).query(
      'account_links',
      where: 'user_id=? AND server_origin=? AND server_user_id=?',
      whereArgs: [user.id, api.baseUrl, response['data']['id']],
    );
    if (links.isEmpty) {
      throw const ApiException(
        401,
        'Account identity does not match this device session.',
      );
    }
    final verified = user.copyWith(role: response['data']['role'] as String);
    await _userRepository.update(verified);
    await api.storage.write(
      key: 'server_lease:${api.baseUrl}:${user.id}',
      value: DateTime.now().add(const Duration(days: 30)).toIso8601String(),
    );
    return verified;
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
    String? recoveryToken,
  }) async {
    _validate(newPassword);
    if (recoveryToken == null || recoveryToken.trim().isEmpty) {
      throw const AuthException(
        'A verified recovery token is required. Local-only accounts require the current password.',
      );
    }
    final reset = await api.request(
      'POST',
      'auth/reset-password',
      authenticated: false,
      body: {
        'email': email,
        'token': recoveryToken,
        'password': newPassword,
        'password_confirmation': newPassword,
      },
    );
    final user = await _userRepository.findByEmail(email);
    if (user != null) {
      final links = await (await database.getDatabase()).query(
        'account_links',
        where: 'user_id=? AND server_origin=? AND server_user_id=?',
        whereArgs: [user.id, api.baseUrl, reset['user_id']],
      );
      if (links.isNotEmpty) {
        await _userRepository.update(
          user.copyWith(passwordHash: await hasher.hash(newPassword)),
        );
        await api.storage.delete(key: 'server_lease:${api.baseUrl}:${user.id}');
      }
    }
    await api.clearToken();
  }

  Future<void> changePassword({
    required UserModel user,
    required String currentPassword,
    required String newPassword,
  }) async {
    AccountSession.instance.requireUser(user.id);
    _validate(newPassword);
    if (!await hasher.verify(currentPassword, user.passwordHash)) {
      throw const AuthException('Current password is incorrect.');
    }
    final db = await database.getDatabase();
    final links = await db.query(
      'account_links',
      where: 'user_id = ?',
      whereArgs: [user.id],
    );
    if (links.isNotEmpty) {
      await api.request(
        'POST',
        'auth/password',
        body: {
          'current_password': currentPassword,
          'password': newPassword,
          'password_confirmation': newPassword,
        },
      );
    }
    await _userRepository.update(
      user.copyWith(
        passwordHash: await hasher.hash(newPassword),
        updatedAt: AppHelpers.nowIso(),
      ),
    );
    await api.storage.delete(key: 'server_lease:${api.baseUrl}:${user.id}');
    await api.clearToken();
  }
}
