import '../../../../core/backend/backend_exceptions.dart';
import '../../../../core/backend/database/database_client.dart';
import '../../domain/entities/booking.dart';
import 'booking_data_source.dart';

class FirebaseBookingDataSourcePlaceholder implements BookingDataSource {
  final DatabaseClient _databaseClient;

  FirebaseBookingDataSourcePlaceholder({required DatabaseClient databaseClient})
      : _databaseClient = databaseClient;

  Never _throwNotConfigured() {
    throw const BackendNotConfiguredException(
      'Bookings Firebase datasource is not connected yet.',
    );
  }

  @override
  Future<Booking> createBooking({
    required String customerId,
    required String providerId,
    required DateTime scheduledAt,
    required String notes,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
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
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<List<Booking>> getCustomerBookings(String customerId) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Stream<List<Booking>> watchCustomerBookings(String customerId) {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Stream<List<Booking>> watchWorkerBookings(String workerId) {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<Booking> updateBookingStatusByWorker({
    required String bookingId,
    required String workerId,
    required String newStatus,
    String? notes,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<Booking> respondToHireRequest({
    required String bookingId,
    required String workerId,
    required bool accept,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<Booking> markPaymentComplete({
    required String bookingId,
    required String customerId,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<Booking> confirmArrival({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<Booking> markJobDone({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String providerId,
    required int rating,
    required String review,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }

  @override
  Future<void> submitReport({
    required String bookingId,
    required String reporterId,
    required String reportedUserId,
    required String reason,
    required String evidence,
  }) async {
    _databaseClient.hashCode;
    _throwNotConfigured();
  }
}
