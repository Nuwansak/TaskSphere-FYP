import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/domain/repositories/booking_repository.dart';
import '../../../chat/presentation/pages/booking_chat_page.dart';

class WorkerBookingDetailPage extends StatelessWidget {
  final Booking booking;

  const WorkerBookingDetailPage({super.key, required this.booking});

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

  Future<void> _respond(
    BuildContext context,
    Booking booking,
    bool accept,
  ) async {
    final workerId = context.read<AuthProvider>().user?.id;
    if (workerId == null) return;
    await context.read<BookingRepository>().respondToHireRequest(
      bookingId: booking.id,
      workerId: workerId,
      accept: accept,
    );
  }

  Future<void> _arrived(BuildContext context, Booking booking) async {
    final workerId = context.read<AuthProvider>().user?.id;
    if (workerId == null) return;
    await context.read<BookingRepository>().confirmArrival(
      bookingId: booking.id,
      userId: workerId,
      isWorker: true,
    );
  }

  Future<void> _done(BuildContext context, Booking booking) async {
    final workerId = context.read<AuthProvider>().user?.id;
    if (workerId == null) return;
    await context.read<BookingRepository>().markJobDone(
      bookingId: booking.id,
      userId: workerId,
      isWorker: true,
    );
  }

  Future<void> _report(BuildContext context, Booking booking) async {
    final workerId = context.read<AuthProvider>().user?.id;
    if (workerId == null) return;
    final reason = TextEditingController();
    final evidence = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Report Customer'),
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
                reporterId: workerId,
                reportedUserId: booking.customerId,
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
        title: const Text('Assigned Booking'),
        backgroundColor: AppTheme.secondaryTeal,
      ),
      backgroundColor: const Color(0xFFF4F8F7),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .doc(booking.id)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final doc = snapshot.data!;
          if (!doc.exists || doc.data() == null) {
            return const Center(child: Text('Booking not found'));
          }
          final b = _mapBooking(doc);
          final canRespond = b.status == 'requested';
          final canArrive = b.status == 'accepted' && !b.workerArrived;
          final canDone = b.paymentStatus == 'paid' && !b.workerMarkedDone && b.status != 'completed';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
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
                        'Assignment Overview',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Status: ${b.status}'),
                      Text('Payment: ${b.paymentStatus}'),
                      Text('Rate: LKR ${b.hourlyRate.toStringAsFixed(0)}/hr'),
                      Text('Total: LKR ${b.totalAmount.toStringAsFixed(0)}'),
                      if (b.extraAmountDue > 0)
                        Text(
                          'Extra payment due: LKR ${b.extraAmountDue.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(b.customerId)
                    .snapshots(),
                builder: (context, customerSnap) {
                  final customer = customerSnap.data?.data();
                  final customerName =
                      customer?['name']?.toString() ?? 'Customer';
                  final customerEmail = customer?['email']?.toString() ?? '-';
                  final customerPhone = customer?['phone']?.toString() ?? '-';
                  final customerImage = customer?['imageUrl']?.toString();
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
                            'Customer Details',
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
                                    (customerImage != null &&
                                        customerImage.isNotEmpty)
                                    ? NetworkImage(customerImage)
                                    : null,
                                child:
                                    (customerImage == null ||
                                        customerImage.isEmpty)
                                    ? const Icon(Icons.person)
                                    : null,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      customerName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    if (canShowContact) ...[
                                      Text(
                                        customerEmail,
                                        style: const TextStyle(fontSize: 13),
                                      ),
                                      Text(
                                        customerPhone,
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
              if (canRespond)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _respond(context, b, true),
                        child: const Text('Accept'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _respond(context, b, false),
                        child: const Text('Reject'),
                      ),
                    ),
                  ],
                ),
              if (canArrive) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _arrived(context, b),
                    child: const Text('Mark Arrived'),
                  ),
                ),
              ],
              if (canDone) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => _done(context, b),
                    child: const Text('Mark Job Done'),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => _report(context, b),
                  child: const Text('Report Customer'),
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
                            title: 'Chat with Customer',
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
