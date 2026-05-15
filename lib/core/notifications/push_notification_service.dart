import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../backend/database/firebase_collections.dart';

class PushNotificationService {
  final FirebaseMessaging? _injectedMessaging;
  final FirebaseFirestore? _injectedFirestore;
  StreamSubscription<String>? _tokenRefreshSub;

  PushNotificationService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _injectedMessaging = messaging,
        _injectedFirestore = firestore;

  FirebaseMessaging get _messaging =>
      _injectedMessaging ?? FirebaseMessaging.instance;
  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  Future<void> registerForUser(String userId) async {
    try {
      // Use a short timeout to prevent hanging on broken devices
      await _messaging.requestPermission().timeout(const Duration(seconds: 2));

      final token = await _messaging.getToken().timeout(const Duration(seconds: 2));
      if (token != null) {
        await _saveToken(userId, token);
      }

      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = _messaging.onTokenRefresh.listen((newToken) async {
        try {
          await _saveToken(userId, newToken);
        } catch (_) {}
      });
    } catch (e) {
      // SILENT FAIL: If the phone is broken, just stop trying. 
      // This prevents the 200+ frame skips in the UI.
      print('PushNotificationService: Safety skip - ${e.toString()}');
    }
  }

  Future<void> unregisterForUser(String userId) async {
    try {
      final token = await _messaging.getToken().timeout(const Duration(seconds: 2));
      if (token != null) {
        await _firestore
            .collection(FirebaseCollections.users)
            .doc(userId)
            .collection('fcmTokens')
            .doc(token)
            .delete();
      }
    } catch (e) {
      // Silence errors during logout so the user isn't stuck logged in
      print('PushNotificationService: Error unregistering token: $e');
    }
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
  }

  Future<void> _saveToken(String userId, String token) {
    return _firestore
        .collection(FirebaseCollections.users)
        .doc(userId)
        .collection('fcmTokens')
        .doc(token)
        .set({
      'token': token,
      'platform': 'flutter',
      'updatedAt': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
