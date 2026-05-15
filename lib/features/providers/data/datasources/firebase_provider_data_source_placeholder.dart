import '../../../../core/backend/backend_exceptions.dart';
import '../../../../core/backend/database/database_client.dart';
import '../../domain/entities/service_provider.dart';
import 'provider_data_source.dart';

class FirebaseProviderDataSourcePlaceholder implements ProviderDataSource {
  final DatabaseClient _databaseClient;

  FirebaseProviderDataSourcePlaceholder({required DatabaseClient databaseClient})
      : _databaseClient = databaseClient;

  Never _throwNotConfigured() {
    throw const BackendNotConfiguredException(
      'Providers Firebase datasource is not connected yet.',
    );
  }

  @override
  Future<List<ServiceProvider>> getProviders({String? category}) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<List<ServiceProvider>> getFeaturedProviders() async {
    _databaseClient.hashCode;
    _throwNotConfigured();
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
    _databaseClient.hashCode;
    _throwNotConfigured();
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
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<List<ServiceProvider>> getProviderServiceCards(String workerUserId) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }
}
