import '../../domain/entities/verification_record.dart';

abstract class VerificationDataSource {
  Future<VerificationRecord> uploadCertificate(String filePath);
}
