import '../entities/verification_record.dart';

abstract class VerificationRepository {
  Future<VerificationRecord> uploadCertificate(String filePath);
}
