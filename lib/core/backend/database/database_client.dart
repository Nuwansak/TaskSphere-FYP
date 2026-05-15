abstract class DatabaseClient {
  Future<Map<String, dynamic>?> read(String collection, String documentId);

  Future<void> write(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  );

  Future<void> update(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  );

  Future<void> delete(String collection, String documentId);
}
