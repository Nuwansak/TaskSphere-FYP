abstract class AnalyticsApi {
  Future<void> submitRating({
    required String bookingId,
    required String providerId,
    required double rating,
    required String feedbackText,
  });

  Future<ProviderAnalytics> getProviderAnalytics(String providerId);
  Future<List<ProviderAnalytics>> getFlaggedProviders();
  Future<List<ProviderAnalytics>> getAllProviderAnalytics();
  Future<List<MarketTrend>> getMarketTrends();
}

class MarketTrend {
  final String serviceCategory;
  final int bookingCount;
  final String region;

  MarketTrend({
    required this.serviceCategory,
    required this.bookingCount,
    this.region = 'All Regions',
  });
}

class ProviderAnalytics {
  final String providerId;
  final double averageRating;
  final int totalRatings;
  final int flaggedCount;
  final String trend; // 'improving', 'declining', 'stable'
  final bool isFlagged;
  final List<String> detectedKeywords;
  final DateTime lastUpdated;

  ProviderAnalytics({
    required this.providerId,
    required this.averageRating,
    required this.totalRatings,
    required this.flaggedCount,
    required this.trend,
    required this.isFlagged,
    required this.detectedKeywords,
    required this.lastUpdated,
  });

  factory ProviderAnalytics.fromFirestore(String id, Map<String, dynamic> data) {
    return ProviderAnalytics(
      providerId: id,
      averageRating: (data['averageRating'] ?? 0.0).toDouble(),
      totalRatings: data['totalRatings'] ?? 0,
      flaggedCount: data['flaggedCount'] ?? 0,
      trend: data['trend'] ?? 'stable',
      isFlagged: data['isFlagged'] ?? false,
      detectedKeywords: List<String>.from(data['detectedKeywords'] ?? []),
      lastUpdated: (data['lastUpdated'] as dynamic)?.toDate() ?? DateTime.now(),
    );
  }
}
