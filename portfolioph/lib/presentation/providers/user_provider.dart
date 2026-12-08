import 'auth_provider.dart';
import 'package:portfolioph/data/models/user_model.dart';
import 'package:portfolioph/data/services/profile_service.dart';

/// Compatibility adapter. Authentication and session handling live in AuthProvider.
class UserProvider extends AuthProvider {
  UserProvider({super.userRepository});
  Future<bool> updateProfile(UserModel user) async {
    try {
      updateCurrentUser(await ProfileService().updateProfile(user));
      return true;
    } catch (_) {
      return false;
    }
  }
}
