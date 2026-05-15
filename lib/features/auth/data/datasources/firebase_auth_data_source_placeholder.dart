import '../../../../core/backend/backend_exceptions.dart';
import '../../../../core/backend/database/database_client.dart';
import '../../domain/entities/user.dart';
import 'auth_data_source.dart';

class FirebaseAuthDataSourcePlaceholder implements AuthDataSource {
  final DatabaseClient _databaseClient;

  FirebaseAuthDataSourcePlaceholder({required DatabaseClient databaseClient})
      : _databaseClient = databaseClient;

  static const _message =
      'Firebase Auth is not connected yet. This is a placeholder datasource. '
      'Wire FirebaseAuth + Firestore and remove placeholder throws.';

  Never _throwNotConfigured() {
    throw const BackendNotConfiguredException(_message);
  }

  @override
  Future<User?> getCurrentUser() async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<AuthResult> login(AuthCredentials credentials) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<User> updateProfile({
    required String userId,
    required String name,
    String? phone,
    String? imageUrl,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<void> logout() async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }
}
