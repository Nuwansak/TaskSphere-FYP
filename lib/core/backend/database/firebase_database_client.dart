import 'package:cloud_firestore/cloud_firestore.dart';

import 'database_client.dart';

class FirebaseDatabaseClient implements DatabaseClient {
  final FirebaseFirestore _firestore;

  FirebaseDatabaseClient({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<Map<String, dynamic>?> read(String collection, String documentId) async {
    final snapshot = await _firestore.collection(collection).doc(documentId).get();
    return snapshot.data();
  }

  @override
  Future<void> write(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) {
    return _firestore.collection(collection).doc(documentId).set(data);
  }

  @override
  Future<void> update(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) {
    return _firestore.collection(collection).doc(documentId).update(data);
  }

  @override
  Future<void> delete(String collection, String documentId) {
    return _firestore.collection(collection).doc(documentId).delete();
  }
}
