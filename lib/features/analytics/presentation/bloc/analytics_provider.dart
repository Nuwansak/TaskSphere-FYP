import 'package:flutter/material.dart';
import '../../../../core/api/analytics_api.dart';
import '../../../../core/backend/analytics_service.dart';

enum AnalyticsStatus { idle, loading, loaded, error }

class AnalyticsProvider extends ChangeNotifier {
  final AnalyticsService _analyticsService = AnalyticsService();

  AnalyticsStatus _status = AnalyticsStatus.idle;
  List<ProviderAnalytics> _flaggedProviders = [];
  List<ProviderAnalytics> _allProviders = [];
  List<MarketTrend> _marketTrends = [];
  String? _errorMessage;

  AnalyticsStatus get status => _status;
  List<ProviderAnalytics> get flaggedProviders => _flaggedProviders;
  List<ProviderAnalytics> get allProviders => _allProviders;
  List<MarketTrend> get marketTrends => _marketTrends;
  String? get errorMessage => _errorMessage;

  Future<void> loadDashboard() async {
    _status = AnalyticsStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _analyticsService.getFlaggedProviders(),
        _analyticsService.getAllProviderAnalytics(),
        _analyticsService.getMarketTrends(),
      ]);

      _flaggedProviders = results[0] as List<ProviderAnalytics>;
      _allProviders = results[1] as List<ProviderAnalytics>;
      _marketTrends = results[2] as List<MarketTrend>;
      _status = AnalyticsStatus.loaded;
    } catch (e) {
      _status = AnalyticsStatus.error;
      _errorMessage = e.toString();
    }

    notifyListeners();
  }

  Future<void> approveProvider(String providerId) async {
    try {
      await _analyticsService.clearFlag(providerId);
      await loadDashboard();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> submitRating({
    required String bookingId,
    required String providerId,
    required String customerId,
    required double rating,
    required String feedbackText,
  }) async {
    _status = AnalyticsStatus.loading;
    notifyListeners();

    try {
      await _analyticsService.submitRating(
        bookingId: bookingId,
        providerId: providerId,
        customerId: customerId,
        rating: rating,
        feedbackText: feedbackText,
      );
      _status = AnalyticsStatus.loaded;
    } catch (e) {
      _status = AnalyticsStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }
}
