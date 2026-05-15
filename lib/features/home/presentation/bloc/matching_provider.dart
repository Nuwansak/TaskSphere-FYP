import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/api/matching_api.dart';
import '../../../../core/backend/matching_service.dart';

enum MatchingStatus { idle, locating, loading, loaded, locationDenied, error }

class MatchingProvider extends ChangeNotifier {
  final MatchingService _matchingService;

  MatchingStatus _status = MatchingStatus.idle;
  List<RankedProvider> _rankedProviders = [];
  String? _selectedCategoryId;
  double? _userLat;
  double? _userLng;
  String? _errorMessage;
  bool _showingAllProviders = false;

  MatchingStatus get status => _status;
  List<RankedProvider> get rankedProviders => _rankedProviders;
  String? get selectedCategoryId => _selectedCategoryId;
  double? get userLat => _userLat;
  double? get userLng => _userLng;
  String? get errorMessage => _errorMessage;
  bool get showingAllProviders => _showingAllProviders;

  MatchingProvider({required MatchingService matchingService})
      : _matchingService = matchingService;

  Future<void> loadMatches(String categoryId) async {
    _selectedCategoryId = categoryId;
    _status = MatchingStatus.locating;
    _errorMessage = null;
    _showingAllProviders = false;
    notifyListeners();

    try {
      Position? position;
      try {
        position = await _matchingService.getUserLocation();
        _userLat = position.latitude;
        _userLng = position.longitude;
      } catch (e) {
        _status = MatchingStatus.locationDenied;
        _errorMessage = e.toString();
        notifyListeners();
        
        // Fallback: Load providers sorted by rating only, without distance filtering
        // We call matching service with a special flag or just handle it here
        // Actually, matching_service.dart's getMatchedProviders requires lat/lng.
        // Let's implement a fallback query.
      }

      if (_status != MatchingStatus.locationDenied) {
        _status = MatchingStatus.loading;
        notifyListeners();

        final matches = await _matchingService.getMatchedProviders(
          categoryId: categoryId,
          userLat: _userLat!,
          userLng: _userLng!,
        );

        _rankedProviders = matches;
        _status = MatchingStatus.loaded;
        
        // Check if distance filter was bypassed (service returns all if none found nearby)
        _showingAllProviders = _rankedProviders.any((p) => p.distanceKm > 30.0);
        
        notifyListeners();
      } else {
        // Fallback: load providers sorted by rating only
        final matches = await _matchingService.getProvidersByRating(
          categoryId: categoryId,
        );
        _rankedProviders = matches;
        _status = MatchingStatus.loaded; // FIX: Ensure status is updated
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error in loadMatches: $e');
      _status = MatchingStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<void> refreshMatches() async {
    if (_selectedCategoryId != null) {
      await loadMatches(_selectedCategoryId!);
    }
  }
}
