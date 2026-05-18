/*
|--------------------------------------------------------------------------
| Firebase Booking Data Source
|--------------------------------------------------------------------------
| This class handles all booking-related Firebase Firestore operations.
| It manages booking creation, updates, payments, reviews,
| reports, notifications, and realtime booking streams.
|--------------------------------------------------------------------------
*/

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/database/firebase_collections.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/booking.dart';
import 'booking_data_source.dart';

class FirebaseBookingDataSource implements BookingDataSource {

  // Firebase Firestore instance
  final FirebaseFirestore _firestore;

  FirebaseBookingDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // Convert Firestore map data into Booking entity
  Booking _mapDocFromMap(String id, Map<String, dynamic> data) {

    // Booking start time
    final startAt = data['startAt'] is Timestamp
        ? (data['startAt'] as Timestamp).toDate()
        : DateTime.now();

    // Booking end time
    final endAt = data['endAt'] is Timestamp
        ? (data['endAt'] as Timestamp).toDate()
        : startAt.add(const Duration(hours: 1));

    return Booking(
      id: id,

      customerId: data['customerId']?.toString() ?? '',

      providerId: data['providerId']?.toString() ?? '',

      serviceTitle: data['serviceTitle']?.toString() ?? 'Service',

      serviceCategory:
          data['serviceCategory']?.toString() ?? 'General',

      scheduledDate: data['scheduledDate'] is Timestamp
          ? (data['scheduledDate'] as Timestamp).toDate()
          : startAt,

      startAt: startAt,

      endAt: endAt,

      requestedHours:
          (data['requestedHours'] as num?)?.toDouble() ??
          endAt.difference(startAt).inMinutes / 60,

      notes: data['notes']?.toString() ?? '',

      status: data['status']?.toString() ?? 'requested',

      paymentStatus:
          data['paymentStatus']?.toString() ?? 'unpaid',

      hourlyRate:
          (data['hourlyRate'] as num?)?.toDouble() ?? 0,

      totalAmount:
          (data['totalAmount'] as num?)?.toDouble() ?? 0,

      customerArrived: data['customerArrived'] == true,

      workerArrived: data['workerArrived'] == true,

      actualStartAt: data['actualStartAt'] is Timestamp
          ? (data['actualStartAt'] as Timestamp).toDate()
          : null,

      actualEndAt: data['actualEndAt'] is Timestamp
          ? (data['actualEndAt'] as Timestamp).toDate()
          : null,

      customerMarkedDone:
          data['customerMarkedDone'] == true,

      workerMarkedDone:
          data['workerMarkedDone'] == true,

      jobDone: data['jobDone'] == true,

      providerContact:
          data['providerContact']?.toString(),

      extraAmountDue:
          (data['extraAmountDue'] as num?)?.toDouble() ?? 0,

      feedbackSubmitted:
          data['feedbackSubmitted'] == true,
    );
  }

  // Convert Firestore document into Booking object
  Booking _mapDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    return _mapDocFromMap(doc.id, doc.data());
  }

  // Create basic booking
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

      scheduledDate: DateTime(
        scheduledAt.year,
        scheduledAt.month,
        scheduledAt.day,
      ),

      startAt: scheduledAt,

      endAt: scheduledAt.add(
        const Duration(hours: 1),
      ),

      hourlyRate: 2500,

      notes: notes,
    );
  }

  // Create detailed hire request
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

    // Validate booking time
    if (endAt.isBefore(startAt) ||
        endAt.isAtSameMomentAs(startAt)) {

      throw ValidationException(
        message: 'End time must be after start time.',
      );
    }

    // Calculate requested hours
    final hours =
        endAt.difference(startAt).inMinutes / 60;

    // Calculate total booking amount
    final totalAmount = hours * hourlyRate;

    // Create Firestore document reference
    final docRef = _firestore
        .collection(FirebaseCollections.bookings)
        .doc();

    // Booking payload data
    final payload = {

      'customerId': customerId,

      'providerId': providerId,

      'serviceTitle': serviceTitle,

      'serviceCategory': serviceCategory,

      'scheduledDate':
          Timestamp.fromDate(scheduledDate),

      'startAt': Timestamp.fromDate(startAt),

      'endAt': Timestamp.fromDate(endAt),

      'requestedHours': hours,

      'notes': notes,

      'status': 'requested',

      'paymentStatus': 'unpaid',

      'hourlyRate': hourlyRate,

      'totalAmount': totalAmount,

      'customerArrived': false,

      'workerArrived': false,

      'customerMarkedDone': false,

      'workerMarkedDone': false,

      'jobDone': false,

      'providerContact': providerContact,

      'createdAt': FieldValue.serverTimestamp(),

      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Save booking in Firestore
    await docRef.set(payload);

    // Notify worker about booking request
    await _firestore
        .collection('users')
        .doc(providerId)
        .collection('notifications')
        .add({

      'title': 'New booking request',

      'body':
          'A customer requested your service: $serviceTitle',

      'type': 'NotificationType.bookingRequested',

      'createdAt': FieldValue.serverTimestamp(),

      'isRead': false,
    });

    return _mapDocFromMap(docRef.id, payload);
  }

  // Get customer bookings
  @override
  Future<List<Booking>> getCustomerBookings(
    String customerId,
  ) async {

    final snapshot = await _firestore
        .collection(FirebaseCollections.bookings)
        .where('customerId', isEqualTo: customerId)
        .orderBy('startAt', descending: true)
        .get();

    return snapshot.docs.map(_mapDoc).toList();
  }

  // Watch customer bookings in realtime
  @override
  Stream<List<Booking>> watchCustomerBookings(
    String customerId,
  ) {

    return _firestore
        .collection(FirebaseCollections.bookings)
        .where('customerId', isEqualTo: customerId)
        .orderBy('startAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(_mapDoc).toList(),
        );
  }

  // Watch worker bookings in realtime
  @override
  Stream<List<Booking>> watchWorkerBookings(
    String workerId,
  ) {

    return _firestore
        .collection(FirebaseCollections.bookings)
        .where('providerId', isEqualTo: workerId)
        .orderBy('startAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(_mapDoc).toList(),
        );
  }

  // Update booking status by worker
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
}