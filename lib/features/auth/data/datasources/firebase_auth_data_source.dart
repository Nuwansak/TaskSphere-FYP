import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;

import '../../../../core/backend/database/firebase_collections.dart';
import '../../domain/entities/user.dart';
import 'auth_data_source.dart';

class FirebaseAuthDataSource implements AuthDataSource {
  final fb.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseAuthDataSource({
    fb.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? fb.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  UserRole _parseRole(String? role) {
    final cleanRole = role?.toLowerCase().trim();
    if (cleanRole == 'admin') return UserRole.admin;
    if (cleanRole == 'service_provider') return UserRole.serviceProvider;
    return UserRole.customer;
  }

  Map<String, dynamic> _userToMap(User user) {
    return {
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'phone': user.phone,
      'imageUrl': user.imageUrl,
      'role': user.role == UserRole.admin 
          ? 'admin' 
          : (user.role == UserRole.serviceProvider ? 'service_provider' : 'customer'),
      'isVerified': user.isVerified,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  User _mapUserDoc(String uid, Map<String, dynamic> data) {
    return User(
      id: uid,
      name: data['name']?.toString() ?? 'Unknown',
      email: data['email']?.toString() ?? '',
      phone: data['phone']?.toString(),
      imageUrl: data['imageUrl']?.toString(),
      role: _parseRole(data['role']?.toString()),
      isVerified: data['isVerified'] == true,
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: (data['updatedAt'] is Timestamp)
          ? (data['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  @override
  Future<User?> getCurrentUser() async {
    final fbUser = _firebaseAuth.currentUser;
    if (fbUser == null) return null;

    final userDoc = await _firestore
        .collection(FirebaseCollections.users)
        .doc(fbUser.uid)
        .get();

    if (!userDoc.exists || userDoc.data() == null) {
      final fallbackUser = User(
        id: fbUser.uid,
        name: fbUser.displayName ?? 'User',
        email: fbUser.email ?? '',
        role: UserRole.customer,
      );
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(fbUser.uid)
          .set(_userToMap(fallbackUser), SetOptions(merge: true));
      return fallbackUser;
    }

    final data = userDoc.data()!;
    // Self-healing: If the document ID inside the data doesn't match the UID, fix it.
    if (data['id'] != fbUser.uid) {
      await _firestore.collection(FirebaseCollections.users).doc(fbUser.uid).update({
        'id': fbUser.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      data['id'] = fbUser.uid;
    }

    return _mapUserDoc(fbUser.uid, data);
  }

  @override
  Future<AuthResult> login(AuthCredentials credentials) async {
    final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
      email: credentials.email,
      password: credentials.password,
    );

    final fbUser = userCredential.user;
    if (fbUser == null) {
      return const AuthResult(success: false, errorMessage: 'Unable to login user');
    }

    final userDoc = await _firestore
        .collection(FirebaseCollections.users)
        .doc(fbUser.uid)
        .get();

    if (!userDoc.exists || userDoc.data() == null) {
      final fallbackUser = User(
        id: fbUser.uid,
        name: fbUser.displayName ?? 'User',
        email: fbUser.email ?? credentials.email,
        role: UserRole.customer,
      );
      await _firestore
          .collection(FirebaseCollections.users)
          .doc(fbUser.uid)
          .set(_userToMap(fallbackUser), SetOptions(merge: true));

      return AuthResult(
        success: true,
        token: await fbUser.getIdToken(),
        user: fallbackUser,
      );
    }

    final data = userDoc.data()!;
    // Self-healing: Ensure identity consistency
    if (data['id'] != fbUser.uid) {
      await _firestore.collection(FirebaseCollections.users).doc(fbUser.uid).update({
        'id': fbUser.uid,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      data['id'] = fbUser.uid;
    }

    final user = _mapUserDoc(fbUser.uid, data);
    return AuthResult(
      success: true,
      token: await fbUser.getIdToken(),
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
    final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    final fbUser = userCredential.user;
    if (fbUser == null) {
      return const AuthResult(success: false, errorMessage: 'Unable to register user');
    }

    await fbUser.updateDisplayName(name);

    final user = User(
      id: fbUser.uid,
      name: name,
      email: email,
      role: role,
      isVerified: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await _firestore
        .collection(FirebaseCollections.users)
        .doc(fbUser.uid)
        .set(_userToMap(user), SetOptions(merge: true));

    return AuthResult(
      success: true,
      token: await fbUser.getIdToken(),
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
    final fbUser = _firebaseAuth.currentUser;
    if (fbUser == null || fbUser.uid != userId) {
      throw Exception('No active authenticated user.');
    }

    final userRef = _firestore.collection(FirebaseCollections.users).doc(userId);
    await userRef.set({
      'name': name.trim(),
      'phone': phone?.trim().isEmpty == true ? null : phone?.trim(),
      'imageUrl': imageUrl?.trim().isEmpty == true ? null : imageUrl?.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await fbUser.updateDisplayName(name.trim());

    final updatedDoc = await userRef.get();
    final data = updatedDoc.data();
    if (data == null) {
      throw Exception('User profile not found after update.');
    }
    return _mapUserDoc(userId, data);
  }

  @override
  Future<void> logout() {
    return _firebaseAuth.signOut();
  }
}
