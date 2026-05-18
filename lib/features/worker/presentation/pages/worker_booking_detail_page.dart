/*
|--------------------------------------------------------------------------
| Worker Booking Detail Page
|--------------------------------------------------------------------------
| This page allows workers/providers to:
| - View assigned booking details
| - Accept or reject requests
| - Mark arrival
| - Mark job as completed
| - Report customers
| - Open booking chat
|--------------------------------------------------------------------------
*/

class WorkerBookingDetailPage extends StatelessWidget {

  // Booking object passed from previous page
  final Booking booking;

  const WorkerBookingDetailPage({
    super.key,
    required this.booking,
  });

  // Converts Firestore booking document into Booking entity
  Booking _mapBooking(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {

    final data = doc.data()!;

    // Booking start time
    final startAt = data['startAt'] is Timestamp
        ? (data['startAt'] as Timestamp).toDate()
        : DateTime.now();

    // Booking end time
    final endAt = data['endAt'] is Timestamp
        ? (data['endAt'] as Timestamp).toDate()
        : startAt.add(const Duration(hours: 1));

    return Booking(

      // Booking ID
      id: doc.id,

      // Customer ID
      customerId:
          data['customerId']?.toString() ?? '',

      // Provider ID
      providerId:
          data['providerId']?.toString() ?? '',

      // Service title
      serviceTitle:
          data['serviceTitle']?.toString() ??
              'Service',

      // Service category
      serviceCategory:
          data['serviceCategory']?.toString() ??
              'General',

      // Scheduled booking date
      scheduledDate:
          data['scheduledDate'] is Timestamp
              ? (data['scheduledDate']
                      as Timestamp)
                  .toDate()
              : startAt,

      // Booking start time
      startAt: startAt,

      // Booking end time
      endAt: endAt,

      // Requested work hours
      requestedHours:
          (data['requestedHours'] as num?)
                  ?.toDouble() ??
              1,

      // Notes from customer
      notes:
          data['notes']?.toString() ?? '',

      // Booking status
      status:
          data['status']?.toString() ??
              'requested',

      // Payment status
      paymentStatus:
          data['paymentStatus']?.toString() ??
              'unpaid',

      // Hourly rate
      hourlyRate:
          (data['hourlyRate'] as num?)
                  ?.toDouble() ??
              0,

      // Total booking amount
      totalAmount:
          (data['totalAmount'] as num?)
                  ?.toDouble() ??
              0,

      // Customer arrival status
      customerArrived:
          data['customerArrived'] == true,

      // Worker arrival status
      workerArrived:
          data['workerArrived'] == true,

      // Actual work start time
      actualStartAt:
          data['actualStartAt'] is Timestamp
              ? (data['actualStartAt']
                      as Timestamp)
                  .toDate()
              : null,

      // Actual work end time
      actualEndAt:
          data['actualEndAt'] is Timestamp
              ? (data['actualEndAt']
                      as Timestamp)
                  .toDate()
              : null,

      // Customer marked job done
      customerMarkedDone:
          data['customerMarkedDone'] ==
              true,

      // Worker marked job done
      workerMarkedDone:
          data['workerMarkedDone'] ==
              true,

      // Final completed state
      jobDone: data['jobDone'] == true,

      // Provider contact details
      providerContact:
          data['providerContact']
              ?.toString(),

      // Additional payment amount
      extraAmountDue:
          (data['extraAmountDue'] as num?)
                  ?.toDouble() ??
              0,
    );
  }

  // Accept or reject booking request
  Future<void> _respond(
    BuildContext context,
    Booking booking,
    bool accept,
  ) async {

    // Current logged in worker ID
    final workerId =
        context.read<AuthProvider>().user?.id;

    if (workerId == null) return;

    await context
        .read<BookingRepository>()
        .respondToHireRequest(
          bookingId: booking.id,
          workerId: workerId,
          accept: accept,
        );
  }

  // Mark worker as arrived
  Future<void> _arrived(
    BuildContext context,
    Booking booking,
  ) async {

    final workerId =
        context.read<AuthProvider>().user?.id;

    if (workerId == null) return;

    await context
        .read<BookingRepository>()
        .confirmArrival(
          bookingId: booking.id,
          userId: workerId,
          isWorker: true,
        );
  }

  // Mark booking as completed
  Future<void> _done(
    BuildContext context,
    Booking booking,
  ) async {

    final workerId =
        context.read<AuthProvider>().user?.id;

    if (workerId == null) return;

    await context
        .read<BookingRepository>()
        .markJobDone(
          bookingId: booking.id,
          userId: workerId,
          isWorker: true,
        );
  }

  // Report customer functionality
  Future<void> _report(
    BuildContext context,
    Booking booking,
  ) async {

    final workerId =
        context.read<AuthProvider>().user?.id;

    if (workerId == null) return;

    // Report reason controller
    final reason = TextEditingController();

    // Evidence controller
    final evidence = TextEditingController();

    await showDialog<void>(

      context: context,

      builder: (ctx) => AlertDialog(

        // Dialog title
        title: const Text('Report Customer'),

        // Dialog content
        content: Column(
          mainAxisSize: MainAxisSize.min,

          children: [

            // Reason input field
            TextField(
              controller: reason,

              decoration: const InputDecoration(
                hintText: 'Reason',
              ),
            ),

            const SizedBox(height: 8),

            // Evidence input field
            TextField(
              controller: evidence,

              decoration: const InputDecoration(
                hintText:
                    'Evidence (URL/text)',
              ),
            ),
          ],
        ),

        actions: [

          // Cancel button
          TextButton(
            onPressed: () =>
                Navigator.pop(ctx),

            child: const Text('Cancel'),
          ),

          // Submit report button
          ElevatedButton(
            onPressed: () async {

              await context
                  .read<BookingRepository>()
                  .submitReport(
                    bookingId: booking.id,
                    reporterId: workerId,
                    reportedUserId:
                        booking.customerId,
                    reason:
                        reason.text.trim(),
                    evidence:
                        evidence.text.trim(),
                  );

              if (ctx.mounted) {
                Navigator.pop(ctx);
              }
            },

            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
}