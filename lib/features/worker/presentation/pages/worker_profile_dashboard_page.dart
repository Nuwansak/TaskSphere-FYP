import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../auth/presentation/pages/user_profile_page.dart';
import '../../../verification/presentation/pages/document_upload_page.dart';

class WorkerProfileDashboardPage extends StatefulWidget {
  const WorkerProfileDashboardPage({super.key});

  @override
  State<WorkerProfileDashboardPage> createState() =>
      _WorkerProfileDashboardPageState();
}

class _WorkerProfileDashboardPageState
    extends State<WorkerProfileDashboardPage> {
  Future<_WorkerDashboardData>? _dataFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _dataFuture ??= _loadData();
  }

  Future<void> _refresh() async {
    setState(() => _dataFuture = _loadData());
    await _dataFuture;
  }

  Future<_WorkerDashboardData> _loadData() async {
    final workerId = context.read<AuthProvider>().user?.id;
    if (workerId == null) {
      throw Exception('No active worker session.');
    }

    final firestore = FirebaseFirestore.instance;

    final bookingsSnap = await firestore
        .collection('bookings')
        .where('providerId', isEqualTo: workerId)
        .get();
    final reviewsSnap = await firestore
        .collection('reviews')
        .where('providerId', isEqualTo: workerId)
        .get();

    var completedJobs = 0;
    var upcomingJobs = 0;
    var inProgressJobs = 0;
    var pendingRequests = 0;
    var totalEarnings = 0.0;

    final now = DateTime.now();
    for (final doc in bookingsSnap.docs) {
      final data = doc.data();
      final status = data['status']?.toString() ?? '';
      final totalAmount = (data['totalAmount'] as num?)?.toDouble() ?? 0;
      final startAt = data['startAt'] is Timestamp
          ? (data['startAt'] as Timestamp).toDate()
          : null;

      if (status == 'completed') {
        completedJobs += 1;
        totalEarnings += totalAmount;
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
    }

    var avgRating = 0.0;
    final reviewDocs = reviewsSnap.docs;
    if (reviewDocs.isNotEmpty) {
      final sum = reviewDocs.fold<double>(
        0,
        (acc, doc) => acc + ((doc.data()['rating'] as num?)?.toDouble() ?? 0),
      );
      avgRating = sum / reviewDocs.length;
    }

    final recentReviews =
        reviewDocs.map((doc) {
          final d = doc.data();
          return _ReviewView(
            rating: (d['rating'] as num?)?.toInt() ?? 0,
            review: d['review']?.toString() ?? '',
            createdAt: d['createdAt'] is Timestamp
                ? (d['createdAt'] as Timestamp).toDate()
                : null,
          );
        }).toList()..sort((a, b) {
          final ad = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bd = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bd.compareTo(ad);
        });

    return _WorkerDashboardData(
      completedJobs: completedJobs,
      upcomingJobs: upcomingJobs,
      inProgressJobs: inProgressJobs,
      pendingRequests: pendingRequests,
      totalReviews: reviewDocs.length,
      averageRating: avgRating,
      totalEarnings: totalEarnings,
      recentReviews: recentReviews.take(6).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return Scaffold(
      backgroundColor: const Color(0xFFF2FBF8),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<_WorkerDashboardData>(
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
                  backgroundColor: AppTheme.secondaryTeal,
                  flexibleSpace: FlexibleSpaceBar(
                    titlePadding: const EdgeInsetsDirectional.only(
                      start: 16,
                      bottom: 14,
                    ),
                    title: const Text('Worker Dashboard'),
                    background: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.secondaryTeal,
                            const Color(0xFF0F766E),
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
                                      user?.name ?? 'Worker',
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
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const DocumentUploadPage(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.verified_user_outlined),
                        label: const Text('Document Verification'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.secondaryTeal,
                          elevation: 0,
                          side: const BorderSide(color: AppTheme.secondaryTeal),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _SummaryCard(
                        title: 'Total Earnings',
                        value: 'LKR ${data.totalEarnings.toStringAsFixed(0)}',
                        subtitle: '${data.completedJobs} completed jobs',
                        color: const Color(0xFF0F766E),
                        icon: Icons.trending_up,
                      ),
                      const SizedBox(height: 14),
                      const _SectionTitle(text: 'Performance Metrics'),
                      const SizedBox(height: 10),
                      _StatWrap(
                        stats: [
                          _StatItem(
                            'Total Reviews',
                            '${data.totalReviews}',
                            Icons.reviews_outlined,
                            const Color(0xFF0369A1),
                          ),
                          _StatItem(
                            'Avg Rating',
                            data.averageRating.toStringAsFixed(1),
                            Icons.star_outline,
                            const Color(0xFF6D28D9),
                          ),
                          _StatItem(
                            'Completed',
                            '${data.completedJobs}',
                            Icons.task_alt_outlined,
                            const Color(0xFF15803D),
                          ),
                          _StatItem(
                            'Upcoming',
                            '${data.upcomingJobs}',
                            Icons.schedule_outlined,
                            const Color(0xFFB45309),
                          ),
                          _StatItem(
                            'In Progress',
                            '${data.inProgressJobs}',
                            Icons.work_history_outlined,
                            const Color(0xFF7C3AED),
                          ),
                          _StatItem(
                            'Pending',
                            '${data.pendingRequests}',
                            Icons.pending_actions_outlined,
                            const Color(0xFFBE123C),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      const _SectionTitle(text: 'Recent Reviews'),
                      const SizedBox(height: 10),
                      if (data.recentReviews.isEmpty)
                        const _EmptyState(text: 'No reviews yet.')
                      else
                        ...data.recentReviews.map(
                          (r) => _ReviewCard(review: r),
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
          colors: [color, color.withValues(alpha: 0.78)],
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
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x100F172A),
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

class _ReviewCard extends StatelessWidget {
  final _ReviewView review;

  const _ReviewCard({required this.review});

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.rate_review_outlined,
              color: Color(0xFF047857),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${review.rating} / 5',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  review.review.isEmpty ? 'No written review' : review.review,
                  style: const TextStyle(color: Color(0xFF334155)),
                ),
              ],
            ),
          ),
          Text(
            _formatDate(review.createdAt),
            style: const TextStyle(fontSize: 11),
          ),
        ],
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

class _WorkerDashboardData {
  final int completedJobs;
  final int upcomingJobs;
  final int inProgressJobs;
  final int pendingRequests;
  final int totalReviews;
  final double averageRating;
  final double totalEarnings;
  final List<_ReviewView> recentReviews;

  const _WorkerDashboardData({
    required this.completedJobs,
    required this.upcomingJobs,
    required this.inProgressJobs,
    required this.pendingRequests,
    required this.totalReviews,
    required this.averageRating,
    required this.totalEarnings,
    required this.recentReviews,
  });
}

class _ReviewView {
  final int rating;
  final String review;
  final DateTime? createdAt;

  const _ReviewView({
    required this.rating,
    required this.review,
    required this.createdAt,
  });
}
