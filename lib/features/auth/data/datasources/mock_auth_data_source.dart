import '../../../../core/network/mock_api_client.dart';
import '../../domain/entities/user.dart';
import 'auth_data_source.dart';

class MockAuthDataSource implements AuthDataSource {
  final MockApiClient _apiClient;
  User? _currentUser;

  MockAuthDataSource({MockApiClient? apiClient})
      : _apiClient = apiClient ?? MockApiClient();

  @override
  Future<User?> getCurrentUser() async => _currentUser;

  @override
  Future<AuthResult> login(AuthCredentials credentials) async {
    final result = await _apiClient.login(
      email: credentials.email,
      password: credentials.password,
    );

    if (result['success'] != true) {
      return AuthResult(
        success: false,
        errorMessage: result['error']?.toString() ?? 'Login failed',
      );
    }

    final userData = result['user'] as Map<String, dynamic>;
    final user = User(
      id: userData['id'].toString(),
      name: userData['name'].toString(),
      email: userData['email'].toString(),
      phone: userData['phone']?.toString(),
      role: userData['role'] == 'service_provider'
          ? UserRole.serviceProvider
          : UserRole.customer,
      isVerified: false,
    );
    _currentUser = user;
    return AuthResult(
      success: true,
      token: result['token']?.toString(),
      user: user,
    );
  }

  @override
  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    await Future<void>.delayed(const Duration(seconds: 1));

    final user = User(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      role: role,
      isVerified: false,
    );
    _currentUser = user;

    return AuthResult(
      success: true,
      token: 'mock_register_token_${DateTime.now().millisecondsSinceEpoch}',
      user: user,
    );
  }

  @override
  Future<User> updateProfile({
    required String userId,
    required String name,
    String? phone,
    String? imageUrl,
  }) async {
    final current = _currentUser;
    if (current == null || current.id != userId) {
      throw Exception('No active user session.');
    }
    final updated = current.copyWith(
      name: name.trim(),
      phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
      imageUrl: imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
      updatedAt: DateTime.now(),
    );
    _currentUser = updated;
    return updated;
  }

  @override
  Future<void> logout() async {
    _currentUser = null;
  }
}
