import '../../domain/entities/booking.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_data_source.dart';

class BookingRepositoryImpl implements BookingRepository {
  final BookingDataSource _dataSource;

  BookingRepositoryImpl({required BookingDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Booking> createBooking({
    required String customerId,
    required String providerId,
    required DateTime scheduledAt,
    required String notes,
  }) {
    return _dataSource.createBooking(
      customerId: customerId,
      providerId: providerId,
      scheduledAt: scheduledAt,
      notes: notes,
    );
  }

  @override
  Future<Booking> createHireRequest({
    required String customerId,
    required String providerId,
    required String serviceTitle,
    required String serviceCategory,
    required DateTime scheduledDate,
    required DateTime startAt,
    required DateTime endAt,
    required double hourlyRate,
    required String notes,
    String? providerContact,
  }) {
    return _dataSource.createHireRequest(
      customerId: customerId,
      providerId: providerId,
      serviceTitle: serviceTitle,
      serviceCategory: serviceCategory,
      scheduledDate: scheduledDate,
      startAt: startAt,
      endAt: endAt,
      hourlyRate: hourlyRate,
      notes: notes,
      providerContact: providerContact,
    );
  }

  @override
  Future<List<Booking>> getCustomerBookings(String customerId) {
    return _dataSource.getCustomerBookings(customerId);
  }

  @override
  Stream<List<Booking>> watchCustomerBookings(String customerId) {
    return _dataSource.watchCustomerBookings(customerId);
  }

  @override
  Stream<List<Booking>> watchWorkerBookings(String workerId) {
    return _dataSource.watchWorkerBookings(workerId);
  }

  @override
  Future<Booking> updateBookingStatusByWorker({
    required String bookingId,
    required String workerId,
    required String newStatus,
    String? notes,
  }) {
    return _dataSource.updateBookingStatusByWorker(
      bookingId: bookingId,
      workerId: workerId,
      newStatus: newStatus,
      notes: notes,
    );
  }

  @override
  Future<Booking> respondToHireRequest({
    required String bookingId,
    required String workerId,
    required bool accept,
  }) {
    return _dataSource.respondToHireRequest(
      bookingId: bookingId,
      workerId: workerId,
      accept: accept,
    );
  }

  @override
  Future<Booking> markPaymentComplete({
    required String bookingId,
    required String customerId,
  }) {
    return _dataSource.markPaymentComplete(
      bookingId: bookingId,
      customerId: customerId,
    );
  }

  @override
  Future<Booking> confirmArrival({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) {
    return _dataSource.confirmArrival(
      bookingId: bookingId,
      userId: userId,
      isWorker: isWorker,
    );
  }

  @override
  Future<Booking> markJobDone({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) {
    return _dataSource.markJobDone(
      bookingId: bookingId,
      userId: userId,
      isWorker: isWorker,
    );
  }

  @override
  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String providerId,
    required int rating,
    required String review,
  }) {
    return _dataSource.submitReview(
      bookingId: bookingId,
      customerId: customerId,
      providerId: providerId,
      rating: rating,
      review: review,
    );
  }

  @override
  Future<void> submitReport({
    required String bookingId,
    required String reporterId,
    required String reportedUserId,
    required String reason,
    required String evidence,
  }) {
    return _dataSource.submitReport(
      bookingId: bookingId,
      reporterId: reporterId,
      reportedUserId: reportedUserId,
      reason: reason,
      evidence: evidence,
    );
  }
}
