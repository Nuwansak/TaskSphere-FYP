import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/backend/database/firebase_collections.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/verification_record.dart';
import 'verification_data_source.dart';

class FirebaseVerificationDataSource implements VerificationDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;
  final fb.FirebaseAuth _firebaseAuth;

  FirebaseVerificationDataSource({
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    fb.FirebaseAuth? firebaseAuth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance,
        _firebaseAuth = firebaseAuth ?? fb.FirebaseAuth.instance;

  @override
  Future<VerificationRecord> uploadCertificate(String filePath) async {
    final currentUser = _firebaseAuth.currentUser;
    if (currentUser == null) {
      throw AuthException(message: 'You must be logged in to upload certificate.');
    }

    final file = File(filePath);
    if (!file.existsSync()) {
      throw ValidationException(message: 'Certificate file not found at path: $filePath');
    }

    final docRef = _firestore.collection(FirebaseCollections.verifications).doc();
    final extension = filePath.contains('.') ? filePath.split('.').last : 'bin';
    final storagePath =
        'verifications/${currentUser.uid}/${docRef.id}/certificate.$extension';

    final uploadTask = await _storage
        .ref(storagePath)
        .putFile(file, SettableMetadata(contentType: 'application/octet-stream'));

    final fileUrl = await uploadTask.ref.getDownloadURL();
    final now = DateTime.now();

    final payload = {
      'certificateId': docRef.id,
      'workerId': currentUser.uid,
      'status': 'pending',
      'moderationStatus': 'pending',
      'message': 'Certificate submitted and pending review.',
      'filePath': storagePath,
      'fileUrl': fileUrl,
      'submittedAt': Timestamp.fromDate(now),
      'moderation': {
        'reviewStatus': 'pending',
        'reviewedBy': null,
        'reviewedAt': null,
        'reason': null,
      },
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };

    await docRef.set(payload);

    return VerificationRecord(
      certificateId: docRef.id,
      workerId: currentUser.uid,
      status: 'pending',
      moderationStatus: 'pending',
      message: 'Certificate submitted and pending review.',
      filePath: storagePath,
      fileUrl: fileUrl,
      submittedAt: now,
    );
  }
}
