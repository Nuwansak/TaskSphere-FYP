import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../bookings/domain/entities/booking.dart';
import '../../../bookings/domain/repositories/booking_repository.dart';
import 'worker_booking_detail_page.dart';

class WorkerBookingsPage extends StatelessWidget {
  const WorkerBookingsPage({super.key});

  Future<Map<String, dynamic>?> _loadUser(String uid) async {
    final snap = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    return snap.data();
  }

  @override
  Widget build(BuildContext context) {
    final workerId = context.watch<AuthProvider>().user?.id;
    if (workerId == null)
      return const Scaffold(body: Center(child: Text('No worker session')));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Bookings'),
        backgroundColor: AppTheme.secondaryTeal,
      ),
      body: StreamBuilder<List<Booking>>(
        stream: context.read<BookingRepository>().watchWorkerBookings(workerId),
        builder: (context, snap) {
          if (!snap.hasData)
            return const Center(child: CircularProgressIndicator());
          final bookings = snap.data!;
          if (bookings.isEmpty)
            return const Center(child: Text('No assigned bookings'));
          return ListView.builder(
            itemCount: bookings.length,
            itemBuilder: (_, i) {
              final b = bookings[i];
              final statusColor = _statusColor(b.status);
              return Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 12,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkerBookingDetailPage(booking: b),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                b.serviceTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                b.status.replaceAll('_', ' '),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Time: ${b.startAt} - ${b.endAt}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Text(
                              'LKR ${b.totalAmount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.secondaryTeal,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '(${b.paymentStatus})',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FutureBuilder<Map<String, dynamic>?>(
                          future: _loadUser(b.customerId),
                          builder: (context, userSnap) {
                            final data = userSnap.data;
                            final customerName =
                                data?['name']?.toString() ?? 'Customer';
                            final customerEmail =
                                data?['email']?.toString() ?? '-';
                            final customerPhone =
                                data?['phone']?.toString() ?? '-';
                            final imageUrl = data?['imageUrl']?.toString();
                            final canShowContact = b.paymentStatus == 'paid';
                            return Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFE2E8F0),
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 16,
                                    backgroundImage:
                                        (imageUrl != null &&
                                            imageUrl.isNotEmpty)
                                        ? NetworkImage(imageUrl)
                                        : null,
                                    child:
                                        (imageUrl == null || imageUrl.isEmpty)
                                        ? const Icon(Icons.person, size: 16)
                                        : null,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          customerName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13,
                                          ),
                                        ),
                                        if (canShowContact) ...[
                                          Text(
                                            customerEmail,
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                          Text(
                                            customerPhone,
                                            style: const TextStyle(
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        const Row(
                          children: [
                            Icon(
                              Icons.open_in_new,
                              size: 16,
                              color: AppTheme.textSecondary,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'Tap to open assigned booking',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

Color _statusColor(String status) {
  switch (status) {
    case 'requested':
      return Colors.orange;
    case 'accepted':
    case 'scheduled':
      return Colors.blue;
    case 'in_progress':
      return Colors.deepPurple;
    case 'completed':
      return Colors.green;
    case 'rejected':
    case 'cancelled':
      return Colors.red;
    case 'awaiting_extra_payment':
      return Colors.brown;
    default:
      return Colors.grey;
  }
}
