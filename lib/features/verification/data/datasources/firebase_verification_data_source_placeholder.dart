import '../../../../core/backend/backend_exceptions.dart';
import '../../../../core/backend/database/database_client.dart';
import '../../domain/entities/verification_record.dart';
import 'verification_data_source.dart';

class FirebaseVerificationDataSourcePlaceholder
    implements VerificationDataSource {
  final DatabaseClient _databaseClient;

  FirebaseVerificationDataSourcePlaceholder({
    required DatabaseClient databaseClient,
  }) : _databaseClient = databaseClient;

  Never _throwNotConfigured() {
    throw const BackendNotConfiguredException(
      'Verification Firebase datasource is not connected yet.',
    );
  }

  @override
  Future<VerificationRecord> uploadCertificate(String filePath) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }
}
