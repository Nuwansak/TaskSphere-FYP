import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:task_spere/core/backend/database/firebase_collections.dart';
import '../api/analytics_api.dart';

class AnalyticsService implements AnalyticsApi {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<String> _negativeKeywords = [
    'rude', 'late', 'no-show', 'unprofessional', 'terrible', 'horrible', 'worst',
    'didn\'t show', 'never came', 'scam', 'fraud', 'dirty', 'damaged', 'aggressive', 'threatening'
  ];

  final List<String> _positiveKeywords = [
    'excellent', 'professional', 'on time', 'great', 'fantastic', 'highly recommend',
    'perfect', 'amazing', 'polite', 'careful', 'thorough'
  ];

  @override
  Future<void> submitRating({
    required String bookingId,
    required String providerId,
    required String customerId,
    required double rating,
    required String feedbackText,
  }) async {
    debugPrint('ANALYTICS: Submitting rating for booking: $bookingId');
    debugPrint('ANALYTICS: Customer ID: $customerId');
    debugPrint('ANALYTICS: Provider ID: $providerId');
    await _firestore.collection('reviews').add({
      'bookingId': bookingId,
      'providerId': providerId,
      'customerId': customerId,
      'rating': rating,
      'review': feedbackText,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // Step A - Keyword scanning
    final lowerFeedback = feedbackText.toLowerCase();
    final List<String> detectedKeywords = [];
    
    for (var kw in _negativeKeywords) {
      if (lowerFeedback.contains(kw.toLowerCase())) {
        detectedKeywords.add(kw);
      }
    }
    for (var kw in _positiveKeywords) {
      if (lowerFeedback.contains(kw.toLowerCase())) {
        detectedKeywords.add(kw);
      }
    }

    final querySnapshot = await _firestore.collection('ratings')
        .where('providerId', isEqualTo: providerId)
        .get();

    final docs = querySnapshot.docs.toList();
    // Sort in memory by createdAt (descending)
    docs.sort((a, b) {
      final aTime = a.data()['createdAt'] as Timestamp?;
      final bTime = b.data()['createdAt'] as Timestamp?;
      if (aTime == null || bTime == null) return 0;
      return bTime.compareTo(aTime);
    });

    final recentRatings = docs.take(10).map((doc) => (doc.data()['rating'] as num).toDouble()).toList();
    
    // Include the new rating
    final allRecentRatings = [rating, ...recentRatings];

    // Step C - Calculate rolling average
    final double rollingAverage = allRecentRatings.reduce((a, b) => a + b) / allRecentRatings.length;

    // Step D - Determine trend
    String trend = 'stable';
    if (allRecentRatings.length >= 6) {
      final recent5Average = allRecentRatings.take(5).reduce((a, b) => a + b) / 5;
      final older5Average = allRecentRatings.skip(5).take(5).reduce((a, b) => a + b) / 5;
      
      if (recent5Average > older5Average + 0.3) {
        trend = 'improving';
      } else if (recent5Average < older5Average - 0.3) {
        trend = 'declining';
      }
    }

    // Step E - Determine flagged status
    final analyticsDoc = await _firestore.collection('provider_analytics').doc(providerId).get();
    final existingData = analyticsDoc.data() ?? {};
    final int existingFlaggedCount = existingData['flaggedCount'] ?? 0;
    final int existingTotalRatings = existingData['totalRatings'] ?? 0;

    bool isFlagged = false;
    int negativeCountInThisFeedback = detectedKeywords.where((kw) => _negativeKeywords.contains(kw)).length;

    if (rollingAverage < 3.0 || negativeCountInThisFeedback >= 2 || existingFlaggedCount >= 3) {
      isFlagged = true;
    }

    // Step F - Write to Firestore in a batch
    final batch = _firestore.batch();

    // 1. Write to ratings/{bookingId}
    final ratingRef = _firestore.collection('ratings').doc(bookingId);
    batch.set(ratingRef, {
      'providerId': providerId,
      'rating': rating,
      'feedbackText': feedbackText,
      'detectedKeywords': detectedKeywords,
      'createdAt': FieldValue.serverTimestamp(),
    });

    // 2. Update bookings/{bookingId}
    final bookingRef = _firestore.collection('bookings').doc(bookingId);
    batch.update(bookingRef, {
      'feedbackKeywords': detectedKeywords,
      'feedbackSubmitted': true,
    });

    // 3. Set (merge: true) provider_analytics/{providerId}
    final analyticsRef = _firestore.collection('provider_analytics').doc(providerId);
    batch.set(analyticsRef, {
      'averageRating': rollingAverage,
      'totalRatings': existingTotalRatings + 1,
      'flaggedCount': isFlagged ? existingFlaggedCount + 1 : existingFlaggedCount,
      'trend': trend,
      'isFlagged': isFlagged,
      'detectedKeywords': detectedKeywords, // Optional: instruction says detectedKeywords in ProviderAnalytics but Step F doesn't explicitly say to update it in the doc. I'll stick to instructions.
      'lastUpdated': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    await batch.commit();
  }

  @override
  Future<ProviderAnalytics> getProviderAnalytics(String providerId) async {
    final doc = await _firestore.collection('provider_analytics').doc(providerId).get();
    if (!doc.exists) {
      throw Exception('Provider analytics not found');
    }
    return ProviderAnalytics.fromFirestore(doc.id, doc.data()!);
  }

  @override
  Future<List<ProviderAnalytics>> getFlaggedProviders() async {
    final querySnapshot = await _firestore.collection('provider_analytics')
        .where('isFlagged', isEqualTo: true)
        .get();

    final providers = querySnapshot.docs.map((doc) => ProviderAnalytics.fromFirestore(doc.id, doc.data())).toList();
    providers.sort((a, b) => a.averageRating.compareTo(b.averageRating));
    return providers;
  }

  @override
  Future<List<ProviderAnalytics>> getAllProviderAnalytics() async {
    final querySnapshot = await _firestore.collection('provider_analytics')
        .orderBy('averageRating', descending: false)
        .get();

    return querySnapshot.docs.map((doc) => ProviderAnalytics.fromFirestore(doc.id, doc.data())).toList();
  }

  @override
  Future<List<MarketTrend>> getMarketTrends() async {
    try {
      final querySnapshot = await _firestore.collection('bookings').get();
      final Map<String, int> counts = {};

      for (var doc in querySnapshot.docs) {
        final category = doc.data()['serviceCategory']?.toString() ?? 'General';
        counts[category] = (counts[category] ?? 0) + 1;
      }

      final trends = counts.entries.map((e) => MarketTrend(
        serviceCategory: e.key,
        bookingCount: e.value,
      )).toList();

      trends.sort((a, b) => b.bookingCount.compareTo(a.bookingCount));
      return trends;
    } catch (e) {
      // Return empty list if permissions denied or other error
      return [];
    }
  }

  // Admin method to clear flag
  Future<void> clearFlag(String providerId) async {
    await _firestore.collection('provider_analytics').doc(providerId).update({
      'isFlagged': false,
      'flaggedCount': 0,
      'lastUpdated': FieldValue.serverTimestamp(),
    });
  }
}
