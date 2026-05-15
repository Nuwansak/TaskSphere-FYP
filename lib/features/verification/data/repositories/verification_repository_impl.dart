import '../../domain/entities/verification_record.dart';
import '../../domain/repositories/verification_repository.dart';
import '../datasources/verification_data_source.dart';

class VerificationRepositoryImpl implements VerificationRepository {
  final VerificationDataSource _dataSource;

  VerificationRepositoryImpl({required VerificationDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<VerificationRecord> uploadCertificate(String filePath) {
    return _dataSource.uploadCertificate(filePath);
  }
}
