import '../backend_exceptions.dart';
import 'database_client.dart';

class FirebaseDatabaseClientPlaceholder implements DatabaseClient {
  const FirebaseDatabaseClientPlaceholder();

  static const _notConfiguredMessage =
      'Firebase backend is not connected yet. Replace this placeholder '
      'with real Firebase initialization and Firestore/Auth wiring.';

  Never _throwNotConfigured() {
    throw const BackendNotConfiguredException(_notConfiguredMessage);
  }

  @override
  Future<Map<String, dynamic>?> read(String collection, String documentId) async {
    _throwNotConfigured();
  }

  @override
  Future<void> write(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    _throwNotConfigured();
  }

  @override
  Future<void> update(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    _throwNotConfigured();
  }

  @override
  Future<void> delete(String collection, String documentId) async {
    _throwNotConfigured();
  }
}
