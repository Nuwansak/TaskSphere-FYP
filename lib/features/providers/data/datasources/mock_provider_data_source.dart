import '../../../../core/errors/exceptions.dart';
import '../../../../core/network/mock_api_client.dart';
import '../../domain/entities/service_provider.dart';
import 'provider_data_source.dart';

class MockProviderDataSource implements ProviderDataSource {
  final MockApiClient _apiClient;
  static final List<ServiceProvider> _customCards = [];

  MockProviderDataSource({MockApiClient? apiClient})
      : _apiClient = apiClient ?? MockApiClient();

  ServiceProvider _map(MockServiceProvider provider) {
    return ServiceProvider(
      id: provider.id,
      name: provider.category,
      category: provider.category,
      imageUrl: provider.imageUrl,
      rating: provider.rating,
      reviewCount: provider.reviewCount,
      hourlyRate: provider.hourlyRate,
      location: provider.location,
      isVerified: provider.isVerified,
      bio: provider.bio,
      skills: provider.skills,
      workerUserId: 'worker_${provider.id}',
      providerName: provider.name,
      coverage: provider.bio,
      galleryImageUrls: provider.imageUrl != null ? [provider.imageUrl!] : [],
    );
  }

  @override
  Future<List<ServiceProvider>> getProviders({String? category}) async {
    if (_customCards.isNotEmpty) {
      final filtered = (category == null || category.isEmpty)
          ? _customCards
          : _customCards.where((e) => e.category == category).toList();
      return filtered;
    }

    final providers = await _apiClient.getServiceProviders(category: category);
    return providers.map(_map).toList();
  }

  @override
  Future<List<ServiceProvider>> getFeaturedProviders() async {
    if (_customCards.isNotEmpty) {
      final verified = _customCards.where((e) => e.isVerified).toList();
      verified.sort((a, b) => b.rating.compareTo(a.rating));
      return verified.take(5).toList();
    }

    final providers = await _apiClient.getFeaturedProviders();
    return providers.map(_map).toList();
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
    final normalized = title.trim().toLowerCase();
    final exists = _customCards.any(
      (e) => e.workerUserId == workerUserId && e.name.trim().toLowerCase() == normalized,
    );
    if (exists) {
      throw ValidationException(
        message: 'You already have a service card with this title.',
      );
    }

    final card = ServiceProvider(
      id: 'service_${DateTime.now().millisecondsSinceEpoch}',
      name: title,
      category: category,
      imageUrl: thumbnailUrl,
      rating: 0,
      reviewCount: 0,
      hourlyRate: hourlyRate,
      location: location,
      isVerified: true,
      bio: bio,
      skills: const [],
      workerUserId: workerUserId,
      providerName: providerName,
      coverage: coverage,
      galleryImageUrls: galleryImageUrls,
    );
    _customCards.insert(0, card);
    return card;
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
    final idx = _customCards.indexWhere(
      (e) => e.id == serviceId && e.workerUserId == workerUserId,
    );
    if (idx == -1) {
      throw ValidationException(message: 'Service card not found.');
    }
    final normalized = title.trim().toLowerCase();
    final exists = _customCards.any(
      (e) =>
          e.id != serviceId &&
          e.workerUserId == workerUserId &&
          e.name.trim().toLowerCase() == normalized,
    );
    if (exists) {
      throw ValidationException(
        message: 'You already have a service card with this title.',
      );
    }

    final updated = _customCards[idx].copyWith(
      name: title,
      category: category,
      imageUrl: thumbnailUrl,
      hourlyRate: hourlyRate,
      location: location,
      bio: bio,
      providerName: providerName,
      coverage: coverage,
      galleryImageUrls: galleryImageUrls,
    );
    _customCards[idx] = updated;
    return updated;
  }

  @override
  Future<List<ServiceProvider>> getProviderServiceCards(String workerUserId) async {
    return _customCards.where((e) => e.workerUserId == workerUserId).toList();
  }
}
