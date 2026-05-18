/*
|--------------------------------------------------------------------------
| Booking Data Source
|--------------------------------------------------------------------------
| This abstract class defines all booking-related database operations.
| Any booking service or repository implementation must follow these methods.
|--------------------------------------------------------------------------
*/

import '../../domain/entities/booking.dart';

abstract class BookingDataSource {

  // Create a basic booking
  Future<Booking> createBooking({
    required String customerId,
    required String providerId,
    required DateTime scheduledAt,
    required String notes,
  });

  // Create a detailed hire request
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

  // Get all bookings for a customer
  Future<List<Booking>> getCustomerBookings(String customerId);

  // Stream customer bookings in realtime
  Stream<List<Booking>> watchCustomerBookings(String customerId);

  // Stream worker bookings in realtime
  Stream<List<Booking>> watchWorkerBookings(String workerId);

  // Worker updates booking status
  Future<Booking> updateBookingStatusByWorker({
    required String bookingId,
    required String workerId,
    required String newStatus,
    String? notes,
  });

  // Accept or reject a hire request
  Future<Booking> respondToHireRequest({
    required String bookingId,
    required String workerId,
    required bool accept,
  });

  // Mark booking payment as completed
  Future<Booking> markPaymentComplete({
    required String bookingId,
    required String customerId,
  });

  // Confirm arrival for worker/customer
  Future<Booking> confirmArrival({
    required String bookingId,
    required String userId,
    required bool isWorker,
  });

  // Mark job as completed
  Future<Booking> markJobDone({
    required String bookingId,
    required String userId,
    required bool isWorker,
  });

  // Submit customer review and rating
  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String providerId,
    required int rating,
    required String review,
  });

  // Submit report against a user
  Future<void> submitReport({
    required String bookingId,
    required String reporterId,
    required String reportedUserId,
    required String reason,
    required String evidence,
  });
}