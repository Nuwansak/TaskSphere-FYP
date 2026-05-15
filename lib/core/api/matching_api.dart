import 'package:geolocator/geolocator.dart';

abstract class MatchingApi {
  Future<List<RankedProvider>> getMatchedProviders({
    required String categoryId,
    required double userLat,
    required double userLng,
    double maxDistanceKm = 30.0,
  });

  Future<List<RankedProvider>> getProvidersByRating({required String categoryId});
  Future<Position> getUserLocation();
}

class RankedProvider {
  final String providerId;
  final String name;
  final double averageRating;
  final double distanceKm;
  final bool availability;
  final double matchScore; // computed ranking score
  final bool isBestMatch; 
  final String categoryId;
  final int completedJobs;
  final String? imageUrl;
  final double hourlyRate;
  final String? workerUserId;
  final bool isVerified;

  RankedProvider({
    required this.providerId,
    required this.name,
    required this.averageRating,
    required this.distanceKm,
    required this.availability,
    required this.matchScore,
    required this.isBestMatch,
    required this.categoryId,
    required this.completedJobs,
    this.imageUrl,
    this.hourlyRate = 1500.0,
    this.workerUserId,
    this.isVerified = false,
  });
}
