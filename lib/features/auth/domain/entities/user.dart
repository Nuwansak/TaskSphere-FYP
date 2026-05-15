enum UserRole { customer, serviceProvider, admin }

class User {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? imageUrl;
  final UserRole role;
  final bool isVerified;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.imageUrl,
    required this.role,
    this.isVerified = false,
    this.createdAt,
    this.updatedAt,
  });

  bool get isCustomer => role == UserRole.customer;
  bool get isServiceProvider => role == UserRole.serviceProvider;
  bool get isAdmin => role == UserRole.admin;

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? imageUrl,
    UserRole? role,
    bool? isVerified,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      imageUrl: imageUrl ?? this.imageUrl,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Auth Credentials
class AuthCredentials {
  final String email;
  final String password;

  const AuthCredentials({
    required this.email,
    required this.password,
  });
}

// Auth Result
class AuthResult {
  final bool success;
  final String? token;
  final User? user;
  final String? errorMessage;

  const AuthResult({
    required this.success,
    this.token,
    this.user,
    this.errorMessage,
  });
}

