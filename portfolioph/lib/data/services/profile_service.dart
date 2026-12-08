import 'account_session.dart';
// lib/data/services/profile_service.dart
// ─────────────────────────────────────────────────────────────────────────────
// Profile service – Sprint 2.
//
// Separated from [AuthService] following the Single Responsibility Principle:
//   AuthService  → authentication only (login / register).
//   ProfileService → profile read / update only.
//
// Depends on [UserRepository] for DB access.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:portfolioph/core/utils/helpers.dart';
import 'package:portfolioph/data/models/user_model.dart';
import 'package:portfolioph/data/repositories/user_repository.dart';

class ProfileService {
  final UserRepository _userRepository;

  ProfileService({UserRepository? userRepository})
    : _userRepository = userRepository ?? UserRepository();

  // ── Read ──────────────────────────────────────────────────────────────────────
  /// Returns the [UserModel] for [userId], or `null` if not found.
  Future<UserModel?> getProfile(int userId) async {
    AccountSession.instance.requireUser(userId);
    return _userRepository.findById(userId);
  }

  // ── Update ────────────────────────────────────────────────────────────────────
  /// Persists [updatedUser] to the database and returns the saved model.
  ///
  /// Automatically bumps [updatedAt] to the current UTC timestamp.
  Future<UserModel> updateProfile(UserModel updatedUser) async {
    AccountSession.instance.requireUser(updatedUser.id);
    final existing = await _userRepository.findById(updatedUser.id!);
    if (existing == null) {
      throw StateError('Account no longer exists.');
    }
    final stamped = updatedUser.copyWith(
      role: existing.role,
      passwordHash: existing.passwordHash,
      updatedAt: AppHelpers.nowIso(),
    );
    await _userRepository.update(stamped);
    return stamped;
  }

  // ── Avatar ────────────────────────────────────────────────────────────────────
  /// Saves [avatarPath] for [userId] and returns the updated model.
  Future<UserModel> updateAvatar({
    required UserModel user,
    required String avatarPath,
  }) async {
    return updateProfile(user.copyWith(avatarPath: avatarPath));
  }
}
