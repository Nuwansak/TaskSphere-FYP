import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../bloc/analytics_provider.dart';
import '../../../../core/api/analytics_api.dart';

class AnalyticsDashboardPage extends StatefulWidget {
  const AnalyticsDashboardPage({super.key});

  @override
  State<AnalyticsDashboardPage> createState() => _AnalyticsDashboardPageState();
}

class _AnalyticsDashboardPageState extends State<AnalyticsDashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnalyticsProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: Consumer<AnalyticsProvider>(
        builder: (context, analyticsProvider, child) {
          if (analyticsProvider.status == AnalyticsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          return CustomScrollView(
            slivers: [
              // Overview Stats
              SliverPadding(
                padding: const EdgeInsets.all(16.0),
                sliver: _buildOverviewGrid(analyticsProvider),
              ),

              // Flagged Providers Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                  child: Text(
                    'Flagged Providers',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: _buildFlaggedProvidersList(analyticsProvider),
              ),

              // User Verifications Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0),
                  child: Text(
                    'User Verifications (Pending)',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: _buildVerificationsList(),
              ),
 
              // Market Trends Section
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0),
                  child: Text(
                    'Market Trends & Demand',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                sliver: _buildMarketTrendsList(analyticsProvider),
              ),

              // Bottom Spacing
              const SliverToBoxAdapter(
                child: SizedBox(height: 32),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildOverviewGrid(AnalyticsProvider provider) {
    final totalProviders = provider.allProviders.length;
    final flaggedCount = provider.flaggedProviders.length;
    final platformAvgRating = totalProviders == 0
        ? 0.0
        : provider.allProviders.map((p) => p.averageRating).reduce((a, b) => a + b) / totalProviders;
    final decliningCount = provider.allProviders.where((p) => p.trend == 'declining').length;

    return SliverGrid.count(
      crossAxisCount: 2,
      crossAxisSpacing: 16,
      mainAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Total Providers', totalProviders.toString(), Colors.blue),
        _buildStatCard('Flagged', flaggedCount.toString(), Colors.red),
        _buildStatCard('Platform Avg', platformAvgRating.toStringAsFixed(1), Colors.orange),
        _buildStatCard('Declining Trend', decliningCount.toString(), Colors.purple),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildFlaggedProvidersList(AnalyticsProvider provider) {
    if (provider.flaggedProviders.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No flagged providers'),
        )),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final p = provider.flaggedProviders[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Provider ID: ${p.providerId}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      _buildTrendIcon(p.trend),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ...List.generate(5, (i) => Icon(
                        i < p.averageRating.round() ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 20,
                      )),
                      const SizedBox(width: 8),
                      Text(p.averageRating.toStringAsFixed(1)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: p.detectedKeywords.map((kw) => Chip(
                      label: Text(kw, style: const TextStyle(fontSize: 10, color: Colors.white)),
                      backgroundColor: Colors.red.shade400,
                      padding: EdgeInsets.zero,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    )).toList(),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => provider.approveProvider(p.providerId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green, 
                        foregroundColor: Colors.white,
                        minimumSize: Size.zero, // Reset theme
                      ),
                      child: const Text('Clear Flag'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
        childCount: provider.flaggedProviders.length,
      ),
    );
  }

  Widget _buildTrendIcon(String trend) {
    switch (trend) {
      case 'improving':
        return const Icon(Icons.arrow_upward, color: Colors.green);
      case 'declining':
        return const Icon(Icons.arrow_downward, color: Colors.red);
      default:
        return const Icon(Icons.remove, color: Colors.grey);
    }
  }

  Widget _buildVerificationsList() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('verifications')
          .where('status', isEqualTo: 'pending')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.data!.docs.isEmpty) {
          return const SliverToBoxAdapter(child: Center(child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No pending verifications'),
          )));
        }

        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final doc = snapshot.data!.docs[index];
              final userId = doc.id;
              final data = doc.data() as Map<String, dynamic>;
              return _VerificationCard(
                userId: userId,
                status: data['status'] ?? 'pending',
                statusColor: data['status'] == 'verified' ? Colors.green : (data['status'] == 'rejected' ? Colors.red : Colors.orange),
                confidence: data['confidence'] ?? 0,
                attemptCount: data['attemptCount'] ?? 1,
                previewText: data['extractedText'] ?? '',
                documentUrl: data['documentUrl'], // PASSING THE URL
                docRef: doc.reference,
                onUpdateStatus: (s) => _updateVerificationStatus(context, doc.reference, s),
              );
            },
            childCount: snapshot.data!.docs.length,
          ),
        );
      },
    );
  }

  Future<void> _updateVerificationStatus(BuildContext context, DocumentReference docRef, String status) async {
    final userId = docRef.id;
    try {
      await docRef.update({'status': status});
      await FirebaseFirestore.instance.collection('users').doc(userId).update({'isVerified': status == 'verified'});
      
      // SPARK WORKAROUND: Notify User
      await FirebaseFirestore.instance.collection('users').doc(userId).collection('notifications').add({
        'title': status == 'verified' ? 'Account Verified' : 'Verification Rejected',
        'body': status == 'verified' 
            ? 'Congratulations! Your document has been approved.' 
            : 'Your document was rejected. Please try again with a clearer image.',
        'type': status == 'verified' ? 'NotificationType.verificationSuccess' : 'NotificationType.verificationFailure',
        'createdAt': FieldValue.serverTimestamp(),
        'isRead': false,
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Status updated to $status')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Widget _buildMarketTrendsList(AnalyticsProvider provider) {
    if (provider.marketTrends.isEmpty) {
      return const SliverToBoxAdapter(
        child: Center(child: Text('No trend data available')),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final trend = provider.marketTrends[index];
          final double percentage = provider.marketTrends.isEmpty 
              ? 0 
              : trend.bookingCount / provider.marketTrends.map((t) => t.bookingCount).reduce((a, b) => a + b);

          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                child: Text('${index + 1}', style: const TextStyle(color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
              ),
              title: Text(trend.serviceCategory, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${trend.bookingCount} bookings | ${trend.region}'),
              trailing: SizedBox(
                width: 60,
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.grey.shade200,
                  color: AppTheme.primaryBlue,
                ),
              ),
            ),
          );
        },
        childCount: provider.marketTrends.length,
      ),
    );
  }
}

class _VerificationCard extends StatelessWidget {
  final String userId;
  final String status;
  final Color statusColor;
  final int confidence;
  final int attemptCount;
  final String previewText;
  final String? documentUrl;
  final DocumentReference docRef;
  final void Function(String) onUpdateStatus;

  const _VerificationCard({
    required this.userId,
    required this.status,
    required this.statusColor,
    required this.confidence,
    required this.attemptCount,
    required this.previewText,
    this.documentUrl,
    required this.docRef,
    required this.onUpdateStatus,
  });

  void _viewDocument(BuildContext context) {
    if (documentUrl == null || documentUrl!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No document uploaded for this request')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog.fullscreen(
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Verify Document'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: InteractiveViewer(
            panEnabled: true,
            boundaryMargin: const EdgeInsets.all(20),
            minScale: 0.5,
            maxScale: 4,
            child: Center(
              child: Image.network(
                documentUrl!,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.error_outline, size: 48, color: Colors.red),
                        SizedBox(height: 16),
                        Text('Could not load image. It might be a PDF or deleted.'),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('users').doc(userId).get(),
      builder: (context, userSnapshot) {
        String displayName = 'Loading...';
        String email = '';
        if (userSnapshot.connectionState == ConnectionState.done && userSnapshot.hasData && userSnapshot.data!.exists) {
          final userData = userSnapshot.data!.data() as Map<String, dynamic>?;
          displayName = userData?['name'] ?? 'Unknown User';
          email = userData?['email'] ?? '';
        }
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        if (email.isNotEmpty) Text(email, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    )),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 10)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('AI Confidence: $confidence% | Attempt: $attemptCount/3'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _viewDocument(context),
                        icon: const Icon(Icons.visibility_outlined, size: 16),
                        label: const Text('View Document', style: TextStyle(fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue.withOpacity(0.1),
                          foregroundColor: AppTheme.primaryBlue,
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (status != 'rejected') 
                      SizedBox(
                        height: 40,
                        child: TextButton(
                          onPressed: () => onUpdateStatus('rejected'), 
                          child: const Text('Reject', style: TextStyle(color: Colors.red)),
                        ),
                      ),
                    const SizedBox(width: AppTheme.smSpacing),
                    if (status != 'verified') 
                      SizedBox(
                        width: 120,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () => onUpdateStatus('verified'), 
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: Size.zero, // Reset theme
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                          ), 
                          child: const Text('Approve', style: TextStyle(fontSize: 12)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
