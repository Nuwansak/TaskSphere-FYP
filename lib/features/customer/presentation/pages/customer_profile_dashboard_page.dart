import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../auth/presentation/pages/user_profile_page.dart';

class CustomerProfileDashboardPage extends StatefulWidget {
  const CustomerProfileDashboardPage({super.key});

  @override
  State<CustomerProfileDashboardPage> createState() =>
      _CustomerProfileDashboardPageState();
}

class _CustomerProfileDashboardPageState
    extends State<CustomerProfileDashboardPage> {
  Future<_CustomerDashboardData>? _dataFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dataFuture ??= _loadData();
  }

  Future<void> _refresh() async {
    setState(() => _dataFuture = _loadData());
    await _dataFuture;
  }

  Future<_CustomerDashboardData> _loadData() async {
    final customerId = context.read<AuthProvider>().user?.id;
    if (customerId == null) {
      throw Exception('No active customer session.');
    }

    final firestore = FirebaseFirestore.instance;
    final bookingsSnap = await firestore
        .collection('bookings')
        .where('customerId', isEqualTo: customerId)
        .get();
    final reviewsSnap = await firestore
        .collection('reviews')
        .where('customerId', isEqualTo: customerId)
        .get();

    var totalJobsOrdered = bookingsSnap.docs.length;
    var completedJobs = 0;
    var upcomingJobs = 0;
    var inProgressJobs = 0;
    var pendingRequests = 0;
    var awaitingPayment = 0;
    var totalSpent = 0.0;

    final now = DateTime.now();
    final recentBookings = <_RecentBookingView>[];

    for (final doc in bookingsSnap.docs) {
      final data = doc.data();
      final status = data['status']?.toString() ?? '';
      final totalAmount = (data['totalAmount'] as num?)?.toDouble() ?? 0;
      final extraDue = (data['extraAmountDue'] as num?)?.toDouble() ?? 0;
      final startAt = data['startAt'] is Timestamp
          ? (data['startAt'] as Timestamp).toDate()
          : null;
      final serviceTitle = data['serviceTitle']?.toString() ?? 'Service';

      if (status == 'completed') {
        completedJobs += 1;
        totalSpent += totalAmount;
      }
      if (status == 'awaiting_extra_payment' && extraDue > 0) {
        awaitingPayment += 1;
      }
      if ((status == 'scheduled' || status == 'accepted') &&
          startAt != null &&
          startAt.isAfter(now)) {
        upcomingJobs += 1;
      }
      if (status == 'in_progress') {
        inProgressJobs += 1;
      }
      if (status == 'requested') {
        pendingRequests += 1;
      }

      recentBookings.add(
        _RecentBookingView(
          serviceTitle: serviceTitle,
          status: status,
          startAt: startAt,
          totalAmount: totalAmount,
        ),
      );
    }

    final ratingsGiven = reviewsSnap.docs.length;
    var avgRatingGiven = 0.0;
    if (ratingsGiven > 0) {
      final sum = reviewsSnap.docs.fold<double>(
        0,
        (acc, doc) => acc + ((doc.data()['rating'] as num?)?.toDouble() ?? 0),
      );
      avgRatingGiven = sum / ratingsGiven;
    }

    recentBookings.sort((a, b) {
      final ad = a.startAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bd = b.startAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bd.compareTo(ad);
    });

    return _CustomerDashboardData(
      totalJobsOrdered: totalJobsOrdered,
      completedJobs: completedJobs,
      upcomingJobs: upcomingJobs,
      inProgressJobs: inProgressJobs,
      pendingRequests: pendingRequests,
      awaitingPayment: awaitingPayment,
      totalSpent: totalSpent,
      ratingsGiven: ratingsGiven,
      averageRatingGiven: avgRatingGiven,
      recentBookings: recentBookings.take(6).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<_CustomerDashboardData>(
          future: _dataFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return ListView(
                children: const [
                  SizedBox(height: 260),
                  Center(child: CircularProgressIndicator()),
                ],
              );
            }
            if (snapshot.hasError) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 80),
                  Text('Failed to load dashboard: ${snapshot.error}'),
                ],
              );
            }

            final data = snapshot.data!;
            return CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverAppBar(
                  expandedHeight: 210,
                  pinned: true,
                  backgroundColor: AppTheme.primaryBlue,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      bottom: 14,
                    ),
                    title: const Text('Customer Dashboard'),
                    background: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.primaryBlue,
                            AppTheme.primaryBlue.withValues(alpha: 0.78),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 48),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 30,
                                backgroundColor: Colors.white24,
                                backgroundImage:
                                    (user?.imageUrl?.isNotEmpty == true)
                                    ? NetworkImage(user!.imageUrl!)
                                    : null,
                                child: (user?.imageUrl?.isNotEmpty == true)
                                    ? null
                                    : const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user?.name ?? 'Customer',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      user?.email ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Colors.white70,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      _DashboardActions(
                        onEdit: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const UserProfilePage(title: 'Edit Profile'),
                            ),
                          );
                        },
                        onLogout: () => context.read<AuthProvider>().logout(),
                      ),
                      const SizedBox(height: 16),
                      _SummaryCard(
                        title: 'Total Spent',
                        value: 'LKR ${data.totalSpent.toStringAsFixed(0)}',
                        subtitle:
                            '${data.completedJobs} completed job${data.completedJobs == 1 ? '' : 's'}',
                        color: const Color(0xFF0D9488),
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      const SizedBox(height: 14),
                      const _SectionTitle(text: 'Your Activity'),
                      const SizedBox(height: 10),
                      _StatWrap(
                        stats: [
                          _StatItem(
                            'Jobs Ordered',
                            '${data.totalJobsOrdered}',
                            Icons.shopping_bag_outlined,
                            const Color(0xFF2563EB),
                          ),
                          _StatItem(
                            'Upcoming',
                            '${data.upcomingJobs}',
                            Icons.event_available_outlined,
                            const Color(0xFFEA580C),
                          ),
                          _StatItem(
                            'In Progress',
                            '${data.inProgressJobs}',
                            Icons.timelapse_outlined,
                            const Color(0xFF7C3AED),
                          ),
                          _StatItem(
                            'Pending',
                            '${data.pendingRequests}',
                            Icons.hourglass_top_outlined,
                            const Color(0xFFDC2626),
                          ),
                          _StatItem(
                            'Awaiting Pay',
                            '${data.awaitingPayment}',
                            Icons.payments_outlined,
                            const Color(0xFFA16207),
                          ),
                          _StatItem(
                            'Ratings Given',
                            '${data.ratingsGiven}',
                            Icons.star_outline,
                            const Color(0xFF0891B2),
                          ),
                          _StatItem(
                            'Avg Rating',
                            data.averageRatingGiven.toStringAsFixed(1),
                            Icons.grade_outlined,
                            const Color(0xFF4F46E5),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const _SectionTitle(text: 'Recent Orders'),
                      const SizedBox(height: 10),
                      if (data.recentBookings.isEmpty)
                        const _EmptyState(text: 'No orders yet.')
                      else
                        ...data.recentBookings.map(
                          (b) => _RecentBookingCard(booking: b),
                        ),
                    ]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _DashboardActions extends StatelessWidget {
  final VoidCallback onEdit;
  final VoidCallback onLogout;

  const _DashboardActions({required this.onEdit, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Profile'),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [color, color.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(subtitle, style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;

  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatItem(this.title, this.value, this.icon, this.color);
}

class _StatWrap extends StatelessWidget {
  final List<_StatItem> stats;

  const _StatWrap({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: stats
          .map(
            (item) => SizedBox(
              width: (MediaQuery.of(context).size.width - 42) / 2,
              child: _StatCard(item: item),
            ),
          )
          .toList(),
    );
  }
}

class _StatCard extends StatelessWidget {
  final _StatItem item;

  const _StatCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F0F172A),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(item.icon, color: item.color, size: 18),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
          ),
          const SizedBox(height: 3),
          Text(
            item.value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _RecentBookingCard extends StatelessWidget {
  final _RecentBookingView booking;

  const _RecentBookingCard({required this.booking});

  String _formatDate(DateTime? date) {
    if (date == null) return 'No date';
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFDBEAFE),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.home_repair_service_outlined,
              color: Color(0xFF1D4ED8),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.serviceTitle,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  'LKR ${booking.totalAmount.toStringAsFixed(0)}',
                  style: const TextStyle(color: Color(0xFF0F766E)),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _StatusPill(status: booking.status),
              const SizedBox(height: 6),
              Text(
                _formatDate(booking.startAt),
                style: const TextStyle(fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    switch (status) {
      case 'completed':
        bg = const Color(0xFFDCFCE7);
        fg = const Color(0xFF166534);
        break;
      case 'in_progress':
        bg = const Color(0xFFEDE9FE);
        fg = const Color(0xFF5B21B6);
        break;
      case 'requested':
        bg = const Color(0xFFFFEDD5);
        fg = const Color(0xFF9A3412);
        break;
      default:
        bg = const Color(0xFFE2E8F0);
        fg = const Color(0xFF334155);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String text;

  const _EmptyState({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(text),
    );
  }
}

class _CustomerDashboardData {
  final int totalJobsOrdered;
  final int completedJobs;
  final int upcomingJobs;
  final int inProgressJobs;
  final int pendingRequests;
  final int awaitingPayment;
  final double totalSpent;
  final int ratingsGiven;
  final double averageRatingGiven;
  final List<_RecentBookingView> recentBookings;

  const _CustomerDashboardData({
    required this.totalJobsOrdered,
    required this.completedJobs,
    required this.upcomingJobs,
    required this.inProgressJobs,
    required this.pendingRequests,
    required this.awaitingPayment,
    required this.totalSpent,
    required this.ratingsGiven,
    required this.averageRatingGiven,
    required this.recentBookings,
  });
}

class _RecentBookingView {
  final String serviceTitle;
  final String status;
  final DateTime? startAt;
  final double totalAmount;

  const _RecentBookingView({
    required this.serviceTitle,
    required this.status,
    required this.startAt,
    required this.totalAmount,
  });
}
