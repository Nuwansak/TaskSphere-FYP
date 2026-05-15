class VerificationRecord {
  final String certificateId;
  final String workerId;
  final String status;
  final String moderationStatus;
  final String message;
  final String filePath;
  final String? fileUrl;
  final DateTime? submittedAt;

  const VerificationRecord({
    required this.certificateId,
    required this.workerId,
    required this.status,
    required this.moderationStatus,
    required this.message,
    required this.filePath,
    this.fileUrl,
    this.submittedAt,
  });
}
