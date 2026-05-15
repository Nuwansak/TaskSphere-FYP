import '../../domain/entities/service_provider.dart';
import '../../domain/repositories/provider_repository.dart';
import '../datasources/provider_data_source.dart';

class ProviderRepositoryImpl implements ProviderRepository {
  final ProviderDataSource _dataSource;

  ProviderRepositoryImpl({required ProviderDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<List<ServiceProvider>> getProviders({String? category}) {
    return _dataSource.getProviders(category: category);
  }

  @override
  Future<List<ServiceProvider>> getFeaturedProviders() {
    return _dataSource.getFeaturedProviders();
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
  }) {
    return _dataSource.createServiceCard(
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
  }) {
    return _dataSource.updateServiceCard(
      serviceId: serviceId,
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
  }

  @override
  Future<List<ServiceProvider>> getProviderServiceCards(String workerUserId) {
    return _dataSource.getProviderServiceCards(workerUserId);
  }
}
