import '../../domain/entities/booking.dart';

abstract class BookingDataSource {
  Future<Booking> createBooking({
    required String customerId,
    required String providerId,
    required DateTime scheduledAt,
    required String notes,
  });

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
  });

  Future<List<Booking>> getCustomerBookings(String customerId);
  Stream<List<Booking>> watchCustomerBookings(String customerId);
  Stream<List<Booking>> watchWorkerBookings(String workerId);

  Future<Booking> updateBookingStatusByWorker({
    required String bookingId,
    required String workerId,
    required String newStatus,
    String? notes,
  });

  Future<Booking> respondToHireRequest({
    required String bookingId,
    required String workerId,
    required bool accept,
  });

  Future<Booking> markPaymentComplete({
    required String bookingId,
    required String customerId,
  });

  Future<Booking> confirmArrival({
    required String bookingId,
    required String userId,
    required bool isWorker,
  });

  Future<Booking> markJobDone({
    required String bookingId,
    required String userId,
    required bool isWorker,
  });

  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String providerId,
    required int rating,
    required String review,
  });

  Future<void> submitReport({
    required String bookingId,
    required String reporterId,
    required String reportedUserId,
    required String reason,
    required String evidence,
  });
}
