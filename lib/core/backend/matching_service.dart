import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import '../api/matching_api.dart';
import '../backend/database/firebase_collections.dart';

class MatchingService implements MatchingApi {
  final FirebaseFirestore _firestore;

  MatchingService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<Position> getUserLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Use a timeout for the entire permission workflow
    return await Future.any([
      Future.delayed(const Duration(seconds: 10), () => throw Exception('Location request timed out')),
      (() async {
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) {
          throw Exception('Location services are disabled.');
        }

        permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            throw Exception('Location permissions are denied');
          }
        }

        if (permission == LocationPermission.deniedForever) {
          throw Exception('Location permissions are permanently denied');
        }

        return await Geolocator.getCurrentPosition(
          timeLimit: const Duration(seconds: 5),
        );
      })(),
    ]);
  }

  double _deg2rad(double deg) {
    return deg * (pi / 180);
  }

  double _calculateDistanceKm(double lat1, double lon1, double lat2, double lon2) {
    const r = 6371; // Earth radius in km
    final dLat = _deg2rad(lat2 - lat1);
    final dLon = _deg2rad(lon2 - lon1);
    
    // Clamp 'a' between 0 and 1 to prevent NaN from sqrt(1-a) due to precision errors
    double a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    a = a.clamp(0.0, 1.0);
    
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return r * c;
  }

  double _calculateScore({
    required double rating,
    required double distanceKm,
    required bool availability,
    required int completedJobs,
  }) {
    final ratingScore = rating * 15; // max 75
    // Distance penalty: Start with 100 and subtract 2.5 points per km.
    // Someone 300km away will get 100 - 750 = -650, losing instantly.
    // Someone 40km away will get 100 - 100 = 0.
    // Someone 5km away will get 100 - 12.5 = 87.5.
    final distanceScore = 100.0 - (distanceKm * 2.5); 
    
    final availabilityBonus = availability ? 20.0 : 0.0;
    final experienceBonus = min(completedJobs / 5.0, 15.0); // max 15
    
    return ratingScore + distanceScore + availabilityBonus + experienceBonus;
  }

  @override
  Future<List<RankedProvider>> getMatchedProviders({
    required String categoryId,
    required double userLat,
    required double userLng,
    double maxDistanceKm = 30.0,
  }) async {
    print('DEBUG: getMatchedProviders starting for $categoryId at ($userLat, $userLng)');
    // Query Firestore providers collection
    final snapshot = await _firestore
        .collection(FirebaseCollections.serviceProviders)
        .where('category', isEqualTo: categoryId)
        .get();
    print('DEBUG: getMatchedProviders query returned ${snapshot.docs.length} docs');

    List<RankedProvider> allProviders = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      final workerUserId = data['workerUserId']?.toString();
      
      // Skip providers without a valid user ID to prevent booking permission issues
      if (workerUserId == null || workerUserId.isEmpty) {
        continue;
      }
      
      double distance = 50.0; 

      if (data['location'] is Map) {
        final loc = data['location'] as Map;
        final pLat = (loc['lat'] as num?)?.toDouble();
        final pLng = (loc['lng'] as num?)?.toDouble();
        if (pLat != null && pLng != null) {
          distance = _calculateDistanceKm(userLat, userLng, pLat, pLng);
        }
      }
      
      final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
      final completedJobs = (data['completedJobs'] as num?)?.toInt() ?? 0;
      
      allProviders.add(RankedProvider(
        providerId: doc.id,
        name: data['title'] ?? data['providerName'] ?? 'Worker',
        averageRating: rating,
        distanceKm: distance,
        availability: true,
        matchScore: _calculateScore(
          rating: rating,
          distanceKm: distance,
          availability: true, 
          completedJobs: completedJobs,
        ),
        isBestMatch: false,
        categoryId: categoryId,
        completedJobs: completedJobs,
        hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? 1500.0,
        workerUserId: data['workerUserId'],
        isVerified: data['isVerified'] ?? false,
        imageUrl: data['thumbnailUrl'] ?? data['imageUrl'],
      ));
    }

    // Sort by score descending
    allProviders.sort((a, b) => b.matchScore.compareTo(a.matchScore));

    // Mark only the #1 top match
    if (allProviders.isNotEmpty) {
      final p = allProviders[0];
      allProviders[0] = RankedProvider(
        providerId: p.providerId,
        name: p.name,
        averageRating: p.averageRating,
        distanceKm: p.distanceKm,
        availability: p.availability,
        matchScore: p.matchScore,
        isBestMatch: true,
        categoryId: p.categoryId,
        completedJobs: p.completedJobs,
        hourlyRate: p.hourlyRate,
        workerUserId: p.workerUserId,
        isVerified: p.isVerified,
        imageUrl: p.imageUrl,
      );
    }

    return allProviders;
  }

  @override
  Future<List<RankedProvider>> getProvidersByRating({
    required String categoryId,
  }) async {
    print('DEBUG: Fetching fallback providers for $categoryId (No Location)');
    
    final snapshot = await _firestore
        .collection(FirebaseCollections.serviceProviders)
        .where('category', isEqualTo: categoryId)
        .get();

    print('DEBUG: Found ${snapshot.docs.length} providers');

    List<RankedProvider> providers = snapshot.docs
        .where((doc) => doc.data()['workerUserId']?.toString().isNotEmpty == true)
        .map((doc) {
      final data = doc.data();
      final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
      final completedJobs = (data['completedJobs'] as num?)?.toInt() ?? 0;
      
      // Calculate a score even without location (based on rating/jobs)
      final score = (rating * 20) + (completedJobs * 0.5);

      return RankedProvider(
        providerId: doc.id,
        name: data['title'] ?? data['providerName'] ?? 'Worker',
        averageRating: rating,
        distanceKm: 0.0,
        availability: true,
        matchScore: score,
        isBestMatch: false,
        categoryId: categoryId,
        completedJobs: completedJobs,
        hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? 1500.0,
        workerUserId: data['workerUserId'],
        isVerified: data['isVerified'] ?? false,
        imageUrl: data['thumbnailUrl'] ?? data['imageUrl'],
      );
    }).toList();

    // Sort by score descending
    providers.sort((a, b) => b.matchScore.compareTo(a.matchScore));
    
    // Mark the top one as Best Match
    if (providers.isNotEmpty) {
      final p = providers[0];
      providers[0] = RankedProvider(
        providerId: p.providerId,
        name: p.name,
        averageRating: p.averageRating,
        distanceKm: p.distanceKm,
        availability: p.availability,
        matchScore: p.matchScore,
        isBestMatch: true, // Show the badge!
        categoryId: p.categoryId,
        completedJobs: p.completedJobs,
        hourlyRate: p.hourlyRate,
        workerUserId: p.workerUserId,
        isVerified: p.isVerified,
        imageUrl: p.imageUrl,
      );
    }
    
    return providers;
  }
}
