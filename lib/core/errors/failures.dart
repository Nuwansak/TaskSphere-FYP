// Base Failure class
abstract class Failure {
  final String message;
  final int? code;

  const Failure({required this.message, this.code});

@override
  List<Object?> get props => [message, code];
}

// Server Failure
class ServerFailure extends Failure {
  const ServerFailure({required super.message, super.code});
}

// Network Failure
class NetworkFailure extends Failure {
  const NetworkFailure({required super.message, super.code});
}

// Cache Failure
class CacheFailure extends Failure {
  const CacheFailure({required super.message, super.code});
}

// Authentication Failure
class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.code});
}

// Validation Failure
class ValidationFailure extends Failure {
  const ValidationFailure({required super.message, super.code});
}

// Permission Failure
class PermissionFailure extends Failure {
  const PermissionFailure({required super.message, super.code});
}

// Voice Failure
class VoiceFailure extends Failure {
  const VoiceFailure({required super.message, super.code});
}

// Health Failure
class HealthFailure extends Failure {
  const HealthFailure({required super.message, super.code});
}

// Unknown Failure
class UnknownFailure extends Failure {
  const UnknownFailure({required super.message, super.code});
}

