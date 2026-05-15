import '../../../../core/network/mock_api_client.dart';
import '../../domain/entities/verification_record.dart';
import 'verification_data_source.dart';

class MockVerificationDataSource implements VerificationDataSource {
  final MockApiClient _apiClient;

  MockVerificationDataSource({MockApiClient? apiClient})
      : _apiClient = apiClient ?? MockApiClient();

  @override
  Future<VerificationRecord> uploadCertificate(String filePath) async {
    final result = await _apiClient.uploadCertificate(filePath);

    return VerificationRecord(
      certificateId: result['certificate_id'].toString(),
      workerId: 'mock_worker',
      status: result['status'].toString(),
      moderationStatus: 'pending',
      message: result['message'].toString(),
      filePath: filePath,
      fileUrl: null,
      submittedAt: DateTime.now(),
    );
  }
}
