import 'dart:async';

import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/booking.dart';
import 'booking_data_source.dart';

class MockBookingDataSource implements BookingDataSource {
  static final List<Booking> _bookings = [];
  static final StreamController<List<Booking>> _controller =
      StreamController<List<Booking>>.broadcast();

  void _emit() => _controller.add(List<Booking>.from(_bookings));

  Booking _copy(Booking b, {
    String? status,
    String? paymentStatus,
    bool? customerArrived,
    bool? workerArrived,
    DateTime? actualStartAt,
    DateTime? actualEndAt,
    bool? customerMarkedDone,
    bool? workerMarkedDone,
    bool? jobDone,
    String? notes,
  }) {
    return Booking(
      id: b.id,
      customerId: b.customerId,
      providerId: b.providerId,
      serviceTitle: b.serviceTitle,
      serviceCategory: b.serviceCategory,
      scheduledDate: b.scheduledDate,
      startAt: b.startAt,
      endAt: b.endAt,
      requestedHours: b.requestedHours,
      notes: notes ?? b.notes,
      status: status ?? b.status,
      paymentStatus: paymentStatus ?? b.paymentStatus,
      hourlyRate: b.hourlyRate,
      totalAmount: b.totalAmount,
      customerArrived: customerArrived ?? b.customerArrived,
      workerArrived: workerArrived ?? b.workerArrived,
      actualStartAt: actualStartAt ?? b.actualStartAt,
      actualEndAt: actualEndAt ?? b.actualEndAt,
      customerMarkedDone: customerMarkedDone ?? b.customerMarkedDone,
      workerMarkedDone: workerMarkedDone ?? b.workerMarkedDone,
      jobDone: jobDone ?? b.jobDone,
      providerContact: b.providerContact,
      extraAmountDue: b.extraAmountDue,
    );
  }

  @override
  Future<Booking> createBooking({
    required String customerId,
    required String providerId,
    required DateTime scheduledAt,
    required String notes,
  }) {
    return createHireRequest(
      customerId: customerId,
      providerId: providerId,
      serviceTitle: 'General Service',
      serviceCategory: 'General',
      scheduledDate: DateTime(scheduledAt.year, scheduledAt.month, scheduledAt.day),
      startAt: scheduledAt,
      endAt: scheduledAt.add(const Duration(hours: 1)),
      hourlyRate: 2500,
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
  }) async {
    if (endAt.isBefore(startAt) || endAt.isAtSameMomentAs(startAt)) {
      throw ValidationException(message: 'Invalid time range');
    }
    final hours = endAt.difference(startAt).inMinutes / 60;
    final booking = Booking(
      id: 'booking_${DateTime.now().millisecondsSinceEpoch}',
      customerId: customerId,
      providerId: providerId,
      serviceTitle: serviceTitle,
      serviceCategory: serviceCategory,
      scheduledDate: scheduledDate,
      startAt: startAt,
      endAt: endAt,
      requestedHours: hours,
      notes: notes,
      status: 'requested',
      paymentStatus: 'unpaid',
      hourlyRate: hourlyRate,
      totalAmount: hourlyRate * hours,
      customerArrived: false,
      workerArrived: false,
      customerMarkedDone: false,
      workerMarkedDone: false,
      jobDone: false,
      providerContact: providerContact,
      extraAmountDue: 0,
    );
    _bookings.insert(0, booking);
    _emit();
    return booking;
  }

  @override
  Future<List<Booking>> getCustomerBookings(String customerId) async {
    return _bookings.where((b) => b.customerId == customerId).toList();
  }

  @override
  Stream<List<Booking>> watchCustomerBookings(String customerId) {
    return _controller.stream
        .map((list) => list.where((b) => b.customerId == customerId).toList())
        .startWith(_bookings.where((b) => b.customerId == customerId).toList());
  }

  @override
  Stream<List<Booking>> watchWorkerBookings(String workerId) {
    return _controller.stream
        .map((list) => list.where((b) => b.providerId == workerId).toList())
        .startWith(_bookings.where((b) => b.providerId == workerId).toList());
  }

  @override
  Future<Booking> updateBookingStatusByWorker({
    required String bookingId,
    required String workerId,
    required String newStatus,
    String? notes,
  }) {
    return respondToHireRequest(
      bookingId: bookingId,
      workerId: workerId,
      accept: newStatus == 'accepted',
    );
  }

  @override
  Future<Booking> respondToHireRequest({
    required String bookingId,
    required String workerId,
    required bool accept,
  }) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    if (i == -1) throw ValidationException(message: 'Booking not found');
    final b = _bookings[i];
    if (b.providerId != workerId) throw AuthException(message: 'Not allowed');
    final updated = _copy(b, status: accept ? 'accepted' : 'rejected');
    _bookings[i] = updated;
    _emit();
    return updated;
  }

  @override
  Future<Booking> markPaymentComplete({
    required String bookingId,
    required String customerId,
  }) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    final b = _bookings[i];
    if (b.customerId != customerId) throw AuthException(message: 'Not allowed');
    final updated = _copy(b, paymentStatus: 'paid', status: 'scheduled');
    _bookings[i] = updated;
    _emit();
    return updated;
  }

  @override
  Future<Booking> confirmArrival({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    final b = _bookings[i];
    final updated = _copy(
      b,
      workerArrived: isWorker ? true : b.workerArrived,
      customerArrived: isWorker ? b.customerArrived : true,
      status: ((isWorker ? true : b.workerArrived) &&
              (isWorker ? b.customerArrived : true))
          ? 'in_progress'
          : b.status,
      actualStartAt: ((isWorker ? true : b.workerArrived) &&
              (isWorker ? b.customerArrived : true) &&
              b.actualStartAt == null)
          ? DateTime.now()
          : b.actualStartAt,
    );
    _bookings[i] = updated;
    _emit();
    return updated;
  }

  @override
  Future<Booking> markJobDone({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) async {
    final i = _bookings.indexWhere((b) => b.id == bookingId);
    final b = _bookings[i];
    final workerDone = isWorker ? true : b.workerMarkedDone;
    final customerDone = isWorker ? b.customerMarkedDone : true;
    final updated = _copy(
      b,
      workerMarkedDone: workerDone,
      customerMarkedDone: customerDone,
      jobDone: workerDone && customerDone,
      status: workerDone && customerDone ? 'completed' : b.status,
      actualEndAt: workerDone && customerDone ? DateTime.now() : b.actualEndAt,
    );
    _bookings[i] = updated;
    _emit();
    return updated;
  }

  @override
  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String providerId,
    required int rating,
    required String review,
  }) async {}

  @override
  Future<void> submitReport({
    required String bookingId,
    required String reporterId,
    required String reportedUserId,
    required String reason,
    required String evidence,
  }) async {}
}

extension _StreamStartWith<T> on Stream<T> {
  Stream<T> startWith(T initial) async* {
    yield initial;
    yield* this;
  }
}
