import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/backend/database/firebase_collections.dart';
import '../../../../core/errors/exceptions.dart';
import '../../domain/entities/booking.dart';
import 'booking_data_source.dart';

class FirebaseBookingDataSource implements BookingDataSource {
  final FirebaseFirestore _firestore;

  FirebaseBookingDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Booking _mapDocFromMap(String id, Map<String, dynamic> data) {
    final startAt = data['startAt'] is Timestamp
        ? (data['startAt'] as Timestamp).toDate()
        : DateTime.now();
    final endAt = data['endAt'] is Timestamp
        ? (data['endAt'] as Timestamp).toDate()
        : startAt.add(const Duration(hours: 1));

    return Booking(
      id: id,
      customerId: data['customerId']?.toString() ?? '',
      providerId: data['providerId']?.toString() ?? '',
      serviceTitle: data['serviceTitle']?.toString() ?? 'Service',
      serviceCategory: data['serviceCategory']?.toString() ?? 'General',
      scheduledDate: data['scheduledDate'] is Timestamp
          ? (data['scheduledDate'] as Timestamp).toDate()
          : startAt,
      startAt: startAt,
      endAt: endAt,
      requestedHours: (data['requestedHours'] as num?)?.toDouble() ??
          endAt.difference(startAt).inMinutes / 60,
      notes: data['notes']?.toString() ?? '',
      status: data['status']?.toString() ?? 'requested',
      paymentStatus: data['paymentStatus']?.toString() ?? 'unpaid',
      hourlyRate: (data['hourlyRate'] as num?)?.toDouble() ?? 0,
      totalAmount: (data['totalAmount'] as num?)?.toDouble() ?? 0,
      customerArrived: data['customerArrived'] == true,
      workerArrived: data['workerArrived'] == true,
      actualStartAt: data['actualStartAt'] is Timestamp
          ? (data['actualStartAt'] as Timestamp).toDate()
          : null,
      actualEndAt: data['actualEndAt'] is Timestamp
          ? (data['actualEndAt'] as Timestamp).toDate()
          : null,
      customerMarkedDone: data['customerMarkedDone'] == true,
      workerMarkedDone: data['workerMarkedDone'] == true,
      jobDone: data['jobDone'] == true,
      providerContact: data['providerContact']?.toString(),
      extraAmountDue: (data['extraAmountDue'] as num?)?.toDouble() ?? 0,
      feedbackSubmitted: data['feedbackSubmitted'] == true,
    );
  }

  Booking _mapDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return _mapDocFromMap(doc.id, doc.data());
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
      scheduledDate: DateTime(
        scheduledAt.year,
        scheduledAt.month,
        scheduledAt.day,
      ),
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
      throw ValidationException(message: 'End time must be after start time.');
    }

    final hours = endAt.difference(startAt).inMinutes / 60;
    final totalAmount = hours * hourlyRate;

    final docRef = _firestore.collection(FirebaseCollections.bookings).doc();

    final payload = {
      'customerId': customerId,
      'providerId': providerId,
      'serviceTitle': serviceTitle,
      'serviceCategory': serviceCategory,
      'scheduledDate': Timestamp.fromDate(scheduledDate),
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

    await docRef.set(payload);

    // SPARK WORKAROUND: Notify Worker
    await _firestore.collection('users').doc(providerId).collection('notifications').add({
      'title': 'New booking request',
      'body': 'A customer requested your service: $serviceTitle',
      'type': 'NotificationType.bookingRequested',
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    return _mapDocFromMap(docRef.id, payload);
  }

  @override
  Future<List<Booking>> getCustomerBookings(String customerId) async {
    final snapshot = await _firestore
        .collection(FirebaseCollections.bookings)
        .where('customerId', isEqualTo: customerId)
        .orderBy('startAt', descending: true)
        .get();

    return snapshot.docs.map(_mapDoc).toList();
  }

  @override
  Stream<List<Booking>> watchCustomerBookings(String customerId) {
    return _firestore
        .collection(FirebaseCollections.bookings)
        .where('customerId', isEqualTo: customerId)
        .orderBy('startAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_mapDoc).toList());
  }

  @override
  Stream<List<Booking>> watchWorkerBookings(String workerId) {
    return _firestore
        .collection(FirebaseCollections.bookings)
        .where('providerId', isEqualTo: workerId)
        .orderBy('startAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_mapDoc).toList());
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
    final docRef = _firestore.collection(FirebaseCollections.bookings).doc(bookingId);
    final result = await _firestore.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw ValidationException(message: 'Booking not found');
      }
      final data = snap.data()!;
      if (data['providerId']?.toString() != workerId) {
        throw AuthException(message: 'Not allowed');
      }
      if (data['status'] != 'requested') {
        throw ValidationException(message: 'Request already processed');
      }
      final status = accept ? 'accepted' : 'rejected';
      tx.update(docRef, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return _mapDocFromMap(snap.id, {...data, 'status': status});
    });

    // Notify Customer (Moved outside transaction)
    _firestore.collection('users').doc(result.customerId).collection('notifications').add({
      'title': result.status == 'accepted' ? 'Booking accepted' : 'Booking rejected',
      'body': result.status == 'accepted' 
          ? 'Your booking for ${result.serviceTitle} was accepted!' 
          : 'Your booking request was declined.',
      'type': result.status == 'accepted' ? 'NotificationType.bookingAccepted' : 'NotificationType.bookingCancelled',
      'createdAt': FieldValue.serverTimestamp(),
      'isRead': false,
    });

    return result;
  }

  @override
  Future<Booking> markPaymentComplete({
    required String bookingId,
    required String customerId,
  }) async {
    final docRef = _firestore.collection(FirebaseCollections.bookings).doc(bookingId);
    return _firestore.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw ValidationException(message: 'Booking not found');
      }
      final data = snap.data()!;
      if (data['customerId']?.toString() != customerId) {
        throw AuthException(message: 'Not allowed');
      }
      final currentPayment = data['paymentStatus']?.toString() ?? 'unpaid';
      final status = data['status']?.toString() ?? '';
      if (currentPayment == 'unpaid' && status != 'accepted') {
        throw ValidationException(
          message: 'Worker must accept the request before payment.',
        );
      }
      if (currentPayment == 'extra_due' && status != 'awaiting_extra_payment') {
        throw ValidationException(message: 'No extra payment is pending.');
      }
      if (currentPayment != 'unpaid' && currentPayment != 'extra_due') {
        throw ValidationException(message: 'Payment is already completed');
      }

      String nextStatus;
      if (currentPayment == 'extra_due') {
        nextStatus = 'completed';
      } else if (data['workerArrived'] == true) {
        nextStatus = 'in_progress';
      } else {
        nextStatus = 'scheduled';
      }

      tx.update(docRef, {
        'paymentStatus': 'paid',
        'status': nextStatus,
        'extraAmountDue': 0.0,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return _mapDocFromMap(
        snap.id,
        {...data, 'paymentStatus': 'paid', 'status': nextStatus, 'extraAmountDue': 0.0},
      );
    });
  }

  @override
  Future<Booking> confirmArrival({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) async {
    final docRef = _firestore.collection(FirebaseCollections.bookings).doc(bookingId);
    return _firestore.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw ValidationException(message: 'Booking not found');
      }
      final data = snap.data()!;
      if (isWorker && data['providerId']?.toString() != userId) {
        throw AuthException(message: 'Not allowed');
      }
      if (!isWorker && data['customerId']?.toString() != userId) {
        throw AuthException(message: 'Not allowed');
      }
      // Workers can arrive before payment, but customers must pay before the job truly starts in progress
      if (!isWorker && (data['paymentStatus']?.toString() ?? 'unpaid') != 'paid') {
        throw ValidationException(message: 'Payment must be completed first.');
      }
      final status = data['status']?.toString() ?? '';
      if (status != 'accepted' && status != 'scheduled' && status != 'in_progress') {
        throw ValidationException(message: 'This booking is not ready for arrival.');
      }
      if (isWorker && data['workerArrived'] == true) {
        throw ValidationException(message: 'Worker already confirmed arrival.');
      }
      if (!isWorker && data['customerArrived'] == true) {
        throw ValidationException(message: 'Customer already confirmed arrival.');
      }

      final update = <String, dynamic>{
        isWorker ? 'workerArrived' : 'customerArrived': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      final workerArrived = (isWorker ? true : data['workerArrived'] == true);
      final customerArrived = (!isWorker ? true : data['customerArrived'] == true);

      if (workerArrived && customerArrived && data['actualStartAt'] == null) {
        update['actualStartAt'] = FieldValue.serverTimestamp();
        update['status'] = 'in_progress';
      }

      tx.update(docRef, update);
      final merged = {...data, ...update};
      return _mapDocFromMap(snap.id, merged);
    });
  }

  @override
  Future<Booking> markJobDone({
    required String bookingId,
    required String userId,
    required bool isWorker,
  }) async {
    final docRef = _firestore.collection(FirebaseCollections.bookings).doc(bookingId);
    final result = await _firestore.runTransaction((tx) async {
      final snap = await tx.get(docRef);
      if (!snap.exists || snap.data() == null) {
        throw ValidationException(message: 'Booking not found');
      }
      final data = snap.data()!;
      if (isWorker && data['providerId']?.toString() != userId) {
        throw AuthException(message: 'Not allowed');
      }
      if (!isWorker && data['customerId']?.toString() != userId) {
        throw AuthException(message: 'Not allowed');
      }
      if (data['status']?.toString() != 'in_progress') {
        throw ValidationException(message: 'Job must be in progress to mark done.');
      }
      if (data['paymentStatus']?.toString() != 'paid') {
        throw ValidationException(message: 'Payment must be completed before marking the job as done.');
      }
      if (isWorker && data['workerArrived'] != true) {
        throw ValidationException(message: 'You must mark arrived first.');
      }
      if (isWorker && data['workerMarkedDone'] == true) {
        throw ValidationException(message: 'Worker already marked done.');
      }
      if (!isWorker && data['customerMarkedDone'] == true) {
        throw ValidationException(message: 'Customer already marked done.');
      }

      final update = <String, dynamic>{
        isWorker ? 'workerMarkedDone' : 'customerMarkedDone': true,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Professional Workflow: If worker marks it done after payment, the job is DONE.
      // We don't need the customer to manually mark it done if they already paid.
      final workerDone = isWorker ? true : data['workerMarkedDone'] == true;
      final shouldComplete = workerDone; // Changed from workerDone && customerDone

      if (shouldComplete) {
        final now = DateTime.now();
        final actualStart = data['actualStartAt'] is Timestamp
            ? (data['actualStartAt'] as Timestamp).toDate()
            : now;
        final actualHours = now.difference(actualStart).inMinutes / 60;
        final requested = (data['requestedHours'] as num?)?.toDouble() ?? 0;
        final rate = (data['hourlyRate'] as num?)?.toDouble() ?? 0;
        final extra = actualHours > requested ? (actualHours - requested) * rate : 0.0;

        update['jobDone'] = true;
        update['actualEndAt'] = FieldValue.serverTimestamp();
        update['extraAmountDue'] = extra;
        update['status'] = extra > 0 ? 'awaiting_extra_payment' : 'completed';
        if (extra > 0) {
          update['paymentStatus'] = 'extra_due';
        }
      }

      tx.update(docRef, update);

      final merged = {...data, ...update};
      return _mapDocFromMap(snap.id, merged);
    });

    // Notify Customer if completed or extra due (Moved outside transaction)
    if (result.jobDone) {
      final isExtra = result.extraAmountDue > 0;
      _firestore.collection('users').doc(result.customerId).collection('notifications').add({
        'title': isExtra ? 'Extra Payment Due' : 'Booking Completed',
        'body': isExtra 
            ? 'The job is done, but there is an extra amount due. Please pay to complete.'
            : 'Your booking for ${result.serviceTitle} is complete!',
        'type': 'NotificationType.bookingCompleted',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });
    }

    return result;
  }

  @override
  Future<void> submitReview({
    required String bookingId,
    required String customerId,
    required String providerId,
    required int rating,
    required String review,
  }) async {
    if (rating < 1 || rating > 5) {
      throw ValidationException(message: 'Rating must be between 1 and 5');
    }

    await _firestore.collection('reviews').add({
      'bookingId': bookingId,
      'customerId': customerId,
      'providerId': providerId,
      'rating': rating,
      'review': review,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> submitReport({
    required String bookingId,
    required String reporterId,
    required String reportedUserId,
    required String reason,
    required String evidence,
  }) async {
    await _firestore.collection('reports').add({
      'bookingId': bookingId,
      'reporterId': reporterId,
      'reportedUserId': reportedUserId,
      'reason': reason,
      'evidence': evidence,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
