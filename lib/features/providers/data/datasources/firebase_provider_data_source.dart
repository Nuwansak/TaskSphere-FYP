import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/database/firebase_collections.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/service_provider.dart';
import 'provider_data_source.dart';

class FirebaseProviderDataSource implements ProviderDataSource {
  final FirebaseFirestore _firestore;

  FirebaseProviderDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  String _normalizeTitle(String title) {
    return title
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
  }

  ServiceProvider _mapDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    return ServiceProvider(
      id: doc.id,
      name: data['title']?.toString() ?? data['name']?.toString() ?? 'Untitled Service',
      category: data['category']?.toString() ?? 'General',
      imageUrl: data['thumbnailUrl']?.toString() ?? data['imageUrl']?.toString(),
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? 0,
      location: data['location']?.toString(),
      isVerified: data['isVerified'] == true,
      bio: data['bio']?.toString(),
      skills: List<String>.from(data['skills'] ?? const []),
      workerUserId: data['workerUserId']?.toString(),
      providerName: data['providerName']?.toString(),
      coverage: data['coverage']?.toString(),
      galleryImageUrls: List<String>.from(data['galleryImageUrls'] ?? const []),
    );
  }

  Map<String, dynamic> _payload({
    required String workerUserId,
    required String providerName,
    required String title,
    required String category,
    required String coverage,
    required double hourlyRate,
    String? thumbnailUrl,
    List<String> galleryImageUrls = const [],
    String? location,
    String? bio,
  }) {
    return {
      'title': title.trim(),
      'providerName': providerName.trim(),
      'workerUserId': workerUserId,
      'normalizedTitle': _normalizeTitle(title),
      'category': category,
      'coverage': coverage,
      'hourlyRate': hourlyRate,
      'thumbnailUrl': thumbnailUrl,
      'galleryImageUrls': galleryImageUrls,
      'location': location,
      'bio': bio,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  @override
  Future<List<ServiceProvider>> getProviders({String? category}) async {
    Query<Map<String, dynamic>> query = _firestore
        .collection(FirebaseCollections.serviceProviders)
        .orderBy('rating', descending: true);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    final snapshot = await query.get();
    return snapshot.docs.map(_mapDoc).toList();
  }

  @override
  Future<List<ServiceProvider>> getFeaturedProviders() async {
    final snapshot = await _firestore
        .collection(FirebaseCollections.serviceProviders)
        .where('isVerified', isEqualTo: true)
        .orderBy('rating', descending: true)
        .limit(5)
        .get();

    return snapshot.docs.map(_mapDoc).toList();
  }

  @override
  Future<ServiceProvider> createServiceCard({
    required String workerUserId,
    required String providerName,
    required String title,
    required String category,
    required String coverage,
    required double hourlyRate,
    String? thumbnailUrl,
    List<String> galleryImageUrls = const [],
    String? location,
    String? bio,
  }) async {
    final normalized = _normalizeTitle(title);
    if (normalized.isEmpty) {
      throw ValidationException(message: 'Service title is required.');
    }

    final docId = '${workerUserId}_$normalized';
    final docRef = _firestore.collection(FirebaseCollections.serviceProviders).doc(docId);

    final payload = {
      ..._payload(
        workerUserId: workerUserId,
        providerName: providerName,
        title: title,
        category: category,
        coverage: coverage,
        hourlyRate: hourlyRate,
        thumbnailUrl: thumbnailUrl,
        galleryImageUrls: galleryImageUrls,
        location: location,
        bio: bio,
      ),
      'rating': 0,
      'reviewCount': 0,
      'isVerified': true,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await _firestore.runTransaction((tx) async {
      final existing = await tx.get(docRef);
      if (existing.exists) {
        throw ValidationException(
          message: 'You already have a service card with this title.',
        );
      }
      tx.set(docRef, payload);
    });

    return ServiceProvider(
      id: docId,
      name: title.trim(),
      category: category,
      imageUrl: thumbnailUrl,
      rating: 0,
      reviewCount: 0,
      hourlyRate: hourlyRate,
      location: location,
      isVerified: true,
      bio: bio,
      workerUserId: workerUserId,
      providerName: providerName,
      coverage: coverage,
      galleryImageUrls: galleryImageUrls,
    );
  }

  @override
  Future<ServiceProvider> updateServiceCard({
    required String serviceId,
    required String workerUserId,
    required String providerName,
    required String title,
    required String category,
    required String coverage,
    required double hourlyRate,
    String? thumbnailUrl,
    List<String> galleryImageUrls = const [],
    String? location,
    String? bio,
  }) async {
    final normalized = _normalizeTitle(title);
    if (normalized.isEmpty) {
      throw ValidationException(message: 'Service title is required.');
    }
    final currentRef = _firestore
        .collection(FirebaseCollections.serviceProviders)
        .doc(serviceId);
    final nextId = '${workerUserId}_$normalized';
    final nextRef = _firestore
        .collection(FirebaseCollections.serviceProviders)
        .doc(nextId);

    await _firestore.runTransaction((tx) async {
      final current = await tx.get(currentRef);
      if (!current.exists || current.data() == null) {
        throw ValidationException(message: 'Service card not found.');
      }
      final currentData = current.data()!;
      if (currentData['workerUserId']?.toString() != workerUserId) {
        throw ValidationException(message: 'You can only edit your own service cards.');
      }

      final payload = _payload(
        workerUserId: workerUserId,
        providerName: providerName,
        title: title,
        category: category,
        coverage: coverage,
        hourlyRate: hourlyRate,
        thumbnailUrl: thumbnailUrl,
        galleryImageUrls: galleryImageUrls,
        location: location,
        bio: bio,
      );

      if (serviceId == nextId) {
        tx.update(currentRef, payload);
        return;
      }

      final next = await tx.get(nextRef);
      if (next.exists) {
        throw ValidationException(
          message: 'You already have a service card with this title.',
        );
      }

      tx.set(nextRef, {
        ...currentData,
        ...payload,
        'createdAt': currentData['createdAt'] ?? FieldValue.serverTimestamp(),
      });
      tx.delete(currentRef);
    });

    final updatedSnapshot = await nextRef.get();
    if (!updatedSnapshot.exists || updatedSnapshot.data() == null) {
      throw ValidationException(message: 'Unable to load updated service card.');
    }
    final data = updatedSnapshot.data()!;
    return ServiceProvider(
      id: updatedSnapshot.id,
      name: data['title']?.toString() ?? title.trim(),
      category: data['category']?.toString() ?? category,
      imageUrl: data['thumbnailUrl']?.toString(),
      rating: (data['rating'] as num?)?.toDouble() ?? 0,
      reviewCount: (data['reviewCount'] as num?)?.toInt() ?? 0,
      hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? hourlyRate,
      location: data['location']?.toString(),
      isVerified: data['isVerified'] == true,
      bio: data['bio']?.toString(),
      skills: List<String>.from(data['skills'] ?? const []),
      workerUserId: data['workerUserId']?.toString(),
      providerName: data['providerName']?.toString(),
      coverage: data['coverage']?.toString(),
      galleryImageUrls: List<String>.from(data['galleryImageUrls'] ?? const []),
    );
  }

  @override
  Future<List<ServiceProvider>> getProviderServiceCards(String workerUserId) async {
    try {
      final snapshot = await _firestore
          .collection(FirebaseCollections.serviceProviders)
          .where('workerUserId', isEqualTo: workerUserId)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs.map(_mapDoc).toList();
    } on FirebaseException catch (e) {
      if (e.code != 'failed-precondition') rethrow;

      // Fallback while composite index is still building.
      final snapshot = await _firestore
          .collection(FirebaseCollections.serviceProviders)
          .where('workerUserId', isEqualTo: workerUserId)
          .get();
      final cards = snapshot.docs.map(_mapDoc).toList();
      cards.sort(
        (a, b) => b.id.compareTo(a.id),
      );
      return cards;
    }
  }
}
