import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/domain/repositories/booking_repository.dart';
import '../../../chat/presentation/pages/booking_chat_page.dart';
import '../../../bookings/presentation/pages/submit_rating_page.dart';

class CustomerBookingDetailPage extends StatelessWidget {
  final Booking booking;

  const CustomerBookingDetailPage({super.key, required this.booking});

  Booking _mapBooking(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final startAt = data['startAt'] is Timestamp
        ? (data['startAt'] as Timestamp).toDate()
        : DateTime.now();
    final endAt = data['endAt'] is Timestamp
        ? (data['endAt'] as Timestamp).toDate()
        : startAt.add(const Duration(hours: 1));
    return Booking(
      id: doc.id,
      customerId: data['customerId']?.toString() ?? '',
      providerId: data['providerId']?.toString() ?? '',
      serviceTitle: data['serviceTitle']?.toString() ?? 'Service',
      serviceCategory: data['serviceCategory']?.toString() ?? 'General',
      scheduledDate: data['scheduledDate'] is Timestamp
          ? (data['scheduledDate'] as Timestamp).toDate()
          : startAt,
      startAt: startAt,
      endAt: endAt,
      requestedHours: (data['requestedHours'] as num?)?.toDouble() ?? 1,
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
    );
  }

  Future<void> _payNow(BuildContext context, Booking booking) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<BookingRepository>().markPaymentComplete(
      bookingId: booking.id,
      customerId: user.id,
    );
  }

  Future<void> _confirmArrived(BuildContext context, Booking booking) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<BookingRepository>().confirmArrival(
      bookingId: booking.id,
      userId: user.id,
      isWorker: false,
    );
  }

  Future<void> _markDone(BuildContext context, Booking booking) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    await context.read<BookingRepository>().markJobDone(
      bookingId: booking.id,
      userId: user.id,
      isWorker: false,
    );
  }

  Future<void> _addReview(BuildContext context, Booking booking) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SubmitRatingPage(
          bookingId: booking.id,
          providerId: booking.providerId,
        ),
      ),
    );
  }

  Future<void> _report(BuildContext context, Booking booking) async {
    final user = context.read<AuthProvider>().user;
    if (user == null) return;
    final reason = TextEditingController();
    final evidence = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Worker'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reason,
              decoration: const InputDecoration(hintText: 'Reason'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: evidence,
              decoration: const InputDecoration(
                hintText: 'Evidence (URL/text)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<BookingRepository>().submitReport(
                bookingId: booking.id,
                reporterId: user.id,
                reportedUserId: booking.providerId,
                reason: reason.text.trim(),
                evidence: evidence.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        backgroundColor: AppTheme.primaryBlue,
      ),
      backgroundColor: const Color(0xFFF4F7FB),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .doc(booking.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final doc = snapshot.data!;
          if (!doc.exists || doc.data() == null) {
            return const Center(child: Text('Booking not found'));
          }
          final b = _mapBooking(doc);
          final canPay =
              (b.workerArrived && b.paymentStatus == 'unpaid') ||
              (b.status == 'awaiting_extra_payment' &&
                  b.paymentStatus == 'extra_due');
          final canArrive = b.paymentStatus == 'paid' && !b.customerArrived;
          // Customers don't mark the job as done anymore, only workers do.
          final canMarkDone = false;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2F80ED), Color(0xFF56CCF2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.serviceTitle,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${b.startAt} - ${b.endAt}',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Card(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Status: ${b.status.toUpperCase()}'),
                      if (b.workerArrived)
                        const Text(
                          'WORKER ARRIVED',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      Text('Payment: ${b.paymentStatus}'),
                      Text('Rate: LKR ${b.hourlyRate.toStringAsFixed(0)}/hr'),
                      Text('Total: LKR ${b.totalAmount.toStringAsFixed(0)}'),
                      if (b.extraAmountDue > 0)
                        Text(
                          'Extra due: LKR ${b.extraAmountDue.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      if (b.providerContact != null &&
                          b.paymentStatus == 'paid')
                        Text('Provider Contact: ${b.providerContact}'),
                      if (b.paymentStatus == 'paid' &&
                          b.providerContact == null)
                        const Text(
                          'Worker contact details will appear here once available.',
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(b.providerId)
                    .snapshots(),
                builder: (context, workerSnap) {
                  final worker = workerSnap.data?.data();
                  final workerName = worker?['name']?.toString() ?? 'Worker';
                  final workerEmail = worker?['email']?.toString() ?? '-';
                  final workerPhone = worker?['phone']?.toString() ?? '-';
                  final workerImage = worker?['imageUrl']?.toString();
                  final canShowContact = b.paymentStatus == 'paid';

                  return Card(
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Worker Details',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundImage:
                                    (workerImage != null &&
                                        workerImage.isNotEmpty)
                                    ? NetworkImage(workerImage)
                                    : null,
                                child:
                                    (workerImage == null || workerImage.isEmpty)
                                    ? const Icon(Icons.person)
                                    : null,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      workerName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (canShowContact) ...[
                                      Text(
                                        workerEmail,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      Text(
                                        workerPhone,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              if (canPay)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _payNow(context, b),
                    child: const Text('Pay Now'),
                  ),
                ),
              if (b.status == 'completed' && !(b.feedbackSubmitted ?? false))
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryBlue,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => _addReview(context, b),
                    child: const Text('Rate & Review Worker'),
                  ),
                ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _report(context, b),
                  child: const Text('Report Worker'),
                ),
              ),
              if (b.status != 'requested' && b.status != 'rejected')
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppTheme.primaryBlue,
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => BookingChatPage(
                            bookingId: b.id,
                            customerId: b.customerId,
                            providerId: b.providerId,
                            title: 'Chat with Worker',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text('Open Chat'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
