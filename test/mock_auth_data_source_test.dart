import 'package:flutter_test/flutter_test.dart';
import 'package:task_spere/features/auth/data/datasources/mock_auth_data_source.dart';
import 'package:task_spere/features/auth/domain/entities/user.dart';

void main() {
  late MockAuthDataSource dataSource;

  setUp(() {
    dataSource = MockAuthDataSource();
  });

  test('login returns a valid user when credentials are provided', () async {
    final result = await dataSource.login(
      const AuthCredentials(email: 'test@example.com', password: 'password123'),
    );

    expect(result.success, isTrue);
    expect(result.user, isNotNull);
    expect(result.user!.email, 'test@example.com');
    expect(result.user!.isCustomer, isTrue);
    expect(result.token, isNotNull);
    expect(await dataSource.getCurrentUser(), equals(result.user));
  });

  test('register creates a new user and stores current user', () async {
    final registerResult = await dataSource.register(
      name: 'Jane Doe',
      email: 'jane@example.com',
      password: 'password123',
      role: UserRole.customer,
    );

    expect(registerResult.success, isTrue);
    expect(registerResult.user, isNotNull);
    expect(registerResult.user!.name, 'Jane Doe');
    expect(registerResult.user!.email, 'jane@example.com');
    expect(registerResult.user!.isCustomer, isTrue);
    expect(await dataSource.getCurrentUser(), equals(registerResult.user));
  });

  test('updateProfile updates the current user information', () async {
    final registerResult = await dataSource.register(
      name: 'Original Name',
      email: 'profile@example.com',
      password: 'password123',
      role: UserRole.customer,
    );

    final updated = await dataSource.updateProfile(
      userId: registerResult.user!.id,
      name: 'Updated Name',
      phone: '+94123456789',
      imageUrl: 'https://example.com/avatar.png',
    );

    expect(updated.name, 'Updated Name');
    expect(updated.phone, '+94123456789');
    expect(updated.imageUrl, 'https://example.com/avatar.png');
    expect(updated.updatedAt, isNotNull);
    expect(await dataSource.getCurrentUser(), equals(updated));
  });

  test('logout clears the current user session', () async {
    await dataSource.login(
      const AuthCredentials(email: 'logout@example.com', password: 'password123'),
    );
    expect(await dataSource.getCurrentUser(), isNotNull);

    await dataSource.logout();
    expect(await dataSource.getCurrentUser(), isNull);
  });
}
