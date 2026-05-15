class Booking {
  final String id;
  final String customerId;
  final String providerId;
  final String serviceTitle;
  final String serviceCategory;
  final DateTime scheduledDate;
  final DateTime startAt;
  final DateTime endAt;
  final double requestedHours;
  final String notes;
  final String status;
  final String paymentStatus;
  final double hourlyRate;
  final double totalAmount;
  final bool customerArrived;
  final bool workerArrived;
  final DateTime? actualStartAt;
  final DateTime? actualEndAt;
  final bool customerMarkedDone;
  final bool workerMarkedDone;
  final bool jobDone;
  final String? providerContact;
  final double extraAmountDue;
  final bool? feedbackSubmitted;

  const Booking({
    required this.id,
    required this.customerId,
    required this.providerId,
    required this.serviceTitle,
    required this.serviceCategory,
    required this.scheduledDate,
    required this.startAt,
    required this.endAt,
    required this.requestedHours,
    required this.notes,
    required this.status,
    required this.paymentStatus,
    required this.hourlyRate,
    required this.totalAmount,
    required this.customerArrived,
    required this.workerArrived,
    this.actualStartAt,
    this.actualEndAt,
    required this.customerMarkedDone,
    required this.workerMarkedDone,
    required this.jobDone,
    this.providerContact,
    required this.extraAmountDue,
    this.feedbackSubmitted,
  });
}
