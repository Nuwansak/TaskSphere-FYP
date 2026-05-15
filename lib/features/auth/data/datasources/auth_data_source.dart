import '../../domain/entities/user.dart';

abstract class AuthDataSource {
  Future<User?> getCurrentUser();

  Future<AuthResult> login(AuthCredentials credentials);

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  });

  Future<User> updateProfile({
    required String userId,
    required String name,
    String? phone,
    String? imageUrl,
  });

  Future<void> logout();
}
