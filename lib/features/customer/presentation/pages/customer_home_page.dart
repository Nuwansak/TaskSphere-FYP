import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/category_chip.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../auth/presentation/bloc/auth_provider.dart';
import '../../../bookings/domain/repositories/booking_repository.dart';
import '../../../providers/domain/entities/service_provider.dart';
import '../../../providers/domain/repositories/provider_repository.dart';
import '../../../home/presentation/bloc/matching_provider.dart';
import '../../../../core/api/matching_api.dart';

class CustomerHomePage extends StatefulWidget {
  const CustomerHomePage({super.key});

  @override
  State<CustomerHomePage> createState() => _CustomerHomePageState();
}

class _CustomerHomePageState extends State<CustomerHomePage> {
  List<ServiceProvider> _providers = [];
  bool _isLoading = true;
  String? _category;
  late MatchingProvider _matchingProvider;

  @override
  void initState() {
    super.initState();
    _matchingProvider = context.read<MatchingProvider>();
    _matchingProvider.addListener(_onMatchingProviderChanged);
    _loadProviders();
  }

  @override
  void dispose() {
    _matchingProvider.removeListener(_onMatchingProviderChanged);
    super.dispose();
  }

  /// Called whenever MatchingProvider changes (e.g., from voice booking).
  /// If voice set a category we haven't selected yet, sync it.
  void _onMatchingProviderChanged() {
    final voiceCategory = _matchingProvider.selectedCategoryId;
    if (voiceCategory != null &&
        voiceCategory != _category &&
        _matchingProvider.status == MatchingStatus.loaded) {
      // Voice booking already loaded results — just update the chip selection
      if (mounted) {
        setState(() => _category = voiceCategory);
      }
    }
  }

  Future<void> _loadProviders() async {
    setState(() => _isLoading = true);
    try {
      if (_category != null) {
        // Use AI Matching if a category is selected
        await context.read<MatchingProvider>().loadMatches(_category!);
      } else {
        // Load all providers normally
        final providers = await context
            .read<ProviderRepository>()
            .getProviders();
        setState(() {
          _providers = providers;
        });
      }
      setState(() => _isLoading = false);
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _book(ServiceProvider provider) async {
    final auth = context.read<AuthProvider>();
    final user = auth.user;
    if (user == null) return;

    DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
    TimeOfDay start = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay end = const TimeOfDay(hour: 12, minute: 0);
    final noteCtrl = TextEditingController();

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => StatefulBuilder(
            builder: (ctx, setDialogState) => AlertDialog(
              title: Text('Hire for ${provider.name}'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _PickerRow(
                      label: 'Date',
                      value:
                          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                      onPick: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                          initialDate: selectedDate,
                        );
                        if (picked != null) {
                          setDialogState(() => selectedDate = picked);
                        }
                      },
                    ),
                    _PickerRow(
                      label: 'Start Time',
                      value: start.format(ctx),
                      onPick: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: start,
                        );
                        if (picked != null) {
                          setDialogState(() => start = picked);
                        }
                      },
                    ),
                    _PickerRow(
                      label: 'End Time',
                      value: end.format(ctx),
                      onPick: () async {
                        final picked = await showTimePicker(
                          context: ctx,
                          initialTime: end,
                        );
                        if (picked != null) {
                          setDialogState(() => end = picked);
                        }
                      },
                    ),
                    TextField(
                      controller: noteCtrl,
                      decoration: const InputDecoration(labelText: 'Notes'),
                      minLines: 2,
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Send Request')),
              ],
            ),
          ),
        ) ??
        false;

    if (!confirmed) return;

    final assignedWorkerId = provider.workerUserId;
    if (assignedWorkerId == null || assignedWorkerId.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: This worker profile is not linked to a user account.')),
        );
      }
      return;
    }
    final startAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      start.hour,
      start.minute,
    );
    final endAt = DateTime(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      end.hour,
      end.minute,
    );

    await context.read<BookingRepository>().createHireRequest(
          customerId: user.id,
          providerId: assignedWorkerId,
          serviceTitle: provider.name,
          serviceCategory: provider.category,
          scheduledDate: DateTime(selectedDate.year, selectedDate.month, selectedDate.day),
          startAt: startAt,
          endAt: endAt,
          hourlyRate: provider.hourlyRate,
          notes: noteCtrl.text.trim().isEmpty ? 'Service request' : noteCtrl.text.trim(),
          providerContact: provider.location,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Request sent to ${provider.providerName ?? provider.name}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Discover Services'),
        backgroundColor: AppTheme.primaryBlue,
      ),
      backgroundColor: const Color(0xFFF3F6FB),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1D4ED8), Color(0xFF06B6D4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Premium Talent, On Demand',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Choose verified workers, compare rates, and book in minutes.',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                CategoryChip(
                  category: 'All',
                  isSelected: _category == null,
                  onTap: () {
                    setState(() => _category = null);
                    _loadProviders();
                  },
                ),
                const SizedBox(width: 8),
                ...AppConstants.serviceCategories.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: CategoryChip(
                      category: category,
                      isSelected: _category == category,
                      onTap: () {
                        setState(() => _category = category);
                        _loadProviders();
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          // Location Status Bar
          Consumer<MatchingProvider>(
            builder: (context, matching, child) {
              if (matching.status == MatchingStatus.locating) {
                return Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  color: AppTheme.primaryBlue.withOpacity(0.1),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Finding your location...', style: TextStyle(fontSize: 12)),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => matching.refreshMatches(),
                        child: const Text('Ask Again', style: TextStyle(fontSize: 11, decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                );
              }
              if (matching.status == MatchingStatus.locationDenied) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: Colors.yellow.shade100,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Enable location for "Best Match" nearby results',
                          style: TextStyle(fontSize: 11, color: Colors.black87),
                        ),
                      ),
                      TextButton(
                        onPressed: () => openAppSettings(),
                        child: const Text('Enable', style: TextStyle(fontSize: 11)),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          Expanded(
            child: Consumer<MatchingProvider>(
              builder: (context, matching, child) {
                final displayProviders = _category != null ? matching.rankedProviders : _providers;
                
                if (_isLoading || (_category != null && matching.status == MatchingStatus.loading)) {
                  return const LoadingWidget(message: 'Loading workers...');
                }

                return ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: displayProviders.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 10),
                    itemBuilder: (_, index) {
                      final item = displayProviders[index];
                      
                      final String name = item is ServiceProvider ? item.name : (item as RankedProvider).name;
                      final String category = item is ServiceProvider ? item.category : (item as RankedProvider).categoryId;
                      final double rating = item is ServiceProvider ? item.rating : (item as RankedProvider).averageRating;
                      final bool isBestMatch = item is RankedProvider ? item.isBestMatch : false;
                      final double? distance = item is RankedProvider ? item.distanceKm : null;

                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: isBestMatch ? Border.all(color: AppTheme.primaryBlue, width: 2) : null,
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x19000000),
                              blurRadius: 12,
                              offset: Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isBestMatch)
                                Container(
                                  margin: const EdgeInsets.only(bottom: 8),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: const Text(
                                    'AI BEST MATCH',
                                    style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          category,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (distance != null)
                                     Text(
                                      '${distance.toStringAsFixed(1)} km away',
                                      style: const TextStyle(fontSize: 11, color: AppTheme.primaryBlue, fontWeight: FontWeight.bold),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () {
                                    // In this simplified view, we only show workers who can be booked
                                    // If it's a RankedProvider, we'd ideally need to fetch the full ServiceProvider object
                                    // For now, we'll assume we can't book directly from the ranked view unless we have the full object
                                    if (item is ServiceProvider) {
                                      _book(item);
                                    } else if (item is RankedProvider) {
                                      // Convert RankedProvider to ServiceProvider for booking
                                      final provider = ServiceProvider(
                                        id: item.providerId,
                                        name: item.name,
                                        category: item.categoryId,
                                        rating: item.averageRating,
                                        hourlyRate: item.hourlyRate,
                                        workerUserId: item.workerUserId,
                                        imageUrl: item.imageUrl,
                                        isVerified: item.isVerified,
                                        reviewCount: 0,
                                      );
                                      _book(provider);
                                    }
                                  },
                                  child: const Text('Hire This Worker'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PickerRow extends StatelessWidget {
  final String label;
  final String value;
  final Future<void> Function() onPick;

  const _PickerRow({
    required this.label,
    required this.value,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 2),
                Text(value),
              ],
            ),
          ),
          TextButton(
            onPressed: onPick,
            child: const Text('Pick'),
          ),
        ],
      ),
    );
  }
}
