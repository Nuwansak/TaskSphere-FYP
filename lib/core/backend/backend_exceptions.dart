class BackendException implements Exception {
  final String message;

  const BackendException(this.message);

  @override
  String toString() => message;
}

class BackendNotConfiguredException extends BackendException {
  const BackendNotConfiguredException(String message) : super(message);
}
