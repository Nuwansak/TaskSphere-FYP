import '../../domain/entities/service_provider.dart';

abstract class ProviderDataSource {
  Future<List<ServiceProvider>> getProviders({String? category});
  Future<List<ServiceProvider>> getFeaturedProviders();

  Future<ServiceProvider> createServiceCard({
    required String workerUserId,
    required String providerName,
    required String title,
    required String category,
    required String coverage,
    required double hourlyRate,
    String? thumbnailUrl,
    List<String> galleryImageUrls,
    String? location,
    String? bio,
  });

  Future<ServiceProvider> updateServiceCard({
    required String serviceId,
    required String workerUserId,
    required String providerName,
    required String title,
    required String category,
    required String coverage,
    required double hourlyRate,
    String? thumbnailUrl,
    List<String> galleryImageUrls,
    String? location,
    String? bio,
  });

  Future<List<ServiceProvider>> getProviderServiceCards(String workerUserId);
}
