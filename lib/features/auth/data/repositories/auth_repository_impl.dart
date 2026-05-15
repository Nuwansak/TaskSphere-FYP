import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _dataSource;

  AuthRepositoryImpl({required AuthDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<User?> getCurrentUser() {
    return _dataSource.getCurrentUser();
  }

  @override
  Future<AuthResult> login(AuthCredentials credentials) {
    return _dataSource.login(credentials);
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) {
    return _dataSource.register(
      name: name,
      email: email,
      password: password,
      role: role,
    );
  }

  @override
  Future<User> updateProfile({
    required String userId,
    required String name,
    String? phone,
    String? imageUrl,
  }) {
    return _dataSource.updateProfile(
      userId: userId,
      name: name,
      phone: phone,
      imageUrl: imageUrl,
    );
  }

  @override
  Future<void> logout() {
    return _dataSource.logout();
  }
}
