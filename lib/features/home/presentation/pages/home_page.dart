import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../providers/domain/entities/service_provider.dart';
import '../../../providers/domain/repositories/provider_repository.dart';
import '../../../../shared/widgets/service_card.dart';
import '../../../../shared/widgets/category_chip.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../shared/widgets/custom_text_field.dart';
import '../../../../shared/widgets/loading_widget.dart';
import '../../../../shared/widgets/custom_button.dart';
import '../bloc/matching_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../voice_booking/presentation/pages/voice_booking_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<ServiceProvider> _providers = [];
  List<ServiceProvider> _featuredProviders = [];
  bool _isLoading = true;
  String? _selectedCategory;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final providerRepository = context.read<ProviderRepository>();
      final providers = await providerRepository.getProviders();
      final featured = await providerRepository.getFeaturedProviders();
      
      setState(() {
        _providers = providers;
        _featuredProviders = featured;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _filterByCategory(String? category) async {
    setState(() {
      _selectedCategory = category;
    });

    if (category != null) {
      context.read<MatchingProvider>().loadMatches(category);
    } else {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: CustomScrollView(
            slivers: [
              // App Bar
              SliverAppBar(
                floating: true,
                backgroundColor: AppTheme.backgroundWhite,
                elevation: 0,
                title: const Text(
                  'TaskSphere',
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    color: AppTheme.textPrimary,
                    onPressed: () {},
                  ),
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    color: AppTheme.textPrimary,
                    onPressed: () {},
                  ),
                ],
              ),
              
              // Search Bar
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppTheme.mdSpacing),
                  child: SearchTextField(
                    controller: _searchController,
                    hint: 'Search for services...',
                    onChanged: (value) {
                      // Implement search
                    },
                    onVoicePressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VoiceBookingPage()),
                      );
                    },
                  ),
                ),
              ),
              
              // Categories
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                      child: Text(
                        'Categories',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTheme.smSpacing),
                    SizedBox(
                      height: 50,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                        children: [
                          CategoryChip(
                            category: 'All',
                            isSelected: _selectedCategory == null,
                            onTap: () => _filterByCategory(null),
                          ),
                          const SizedBox(width: 8),
                          ...AppConstants.serviceCategories
                              .map((category) => Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: CategoryChip(
                                      category: category,
                                      isSelected: _selectedCategory == category,
                                      onTap: () => _filterByCategory(category),
                                    ),
                                  ))
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SliverToBoxAdapter(
                child: SizedBox(height: AppTheme.lgSpacing),
              ),
              
              // Featured Section
              if (_featuredProviders.isNotEmpty) ...[
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                    child: Text(
                      'Featured Professionals',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.smSpacing),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 200,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                      itemCount: _featuredProviders.length,
                      itemBuilder: (context, index) {
                        final provider = _featuredProviders[index];
                        return Container(
                          width: 280,
                          margin: const EdgeInsets.only(right: 12),
                          child: _FeaturedCard(
                            name: provider.name,
                            category: provider.category,
                            rating: provider.rating,
                            imageUrl: provider.imageUrl,
                            isVerified: provider.isVerified,
                            onTap: () {},
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppTheme.lgSpacing),
                ),
              ],
              
              // Location Status Bar
              Consumer<MatchingProvider>(
                builder: (context, matching, child) {
                  if (matching.status == MatchingStatus.locating) {
                    return SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        color: AppTheme.primaryBlue.withOpacity(0.1),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Finding your location...',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (matching.status == MatchingStatus.locationDenied) {
                    return SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        color: Colors.yellow.shade100,
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Showing providers by rating — enable location for nearby results',
                                style: TextStyle(fontSize: 12, color: Colors.black87),
                              ),
                            ),
                            TextButton(
                              onPressed: () => openAppSettings(),
                              child: const Text('Enable'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  if (matching.showingAllProviders) {
                    return SliverToBoxAdapter(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        color: Colors.grey.shade200,
                        child: const Center(
                          child: Text(
                            'No providers found within 30km — showing all available',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ),
                      ),
                    );
                  }
                  return const SliverToBoxAdapter(child: SizedBox.shrink());
                },
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: AppTheme.smSpacing),
              ),
              
              // Provider List Section Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                  child: Consumer<MatchingProvider>(
                    builder: (context, matching, child) {
                      final count = _selectedCategory != null 
                          ? matching.rankedProviders.length 
                          : _providers.length;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _selectedCategory != null 
                                ? '$_selectedCategory Providers' 
                                : 'All Providers',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            '$count found',
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: AppTheme.smSpacing),
              ),
              
              // Provider List
              Consumer<MatchingProvider>(
                builder: (context, matching, child) {
                  if (_selectedCategory != null) {
                    if (matching.status == MatchingStatus.loading) {
                      return const SliverFillRemaining(
                        child: LoadingWidget(message: 'Loading matched providers...'),
                      );
                    }
                    if (matching.rankedProviders.isEmpty) {
                      return const SliverFillRemaining(
                        child: Center(
                          child: Text('No matching providers found'),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final ranked = matching.rankedProviders[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppTheme.mdSpacing),
                              child: ServiceCard(
                                name: ranked.name,
                                category: ranked.categoryId,
                                rating: ranked.averageRating,
                                reviewCount: ranked.completedJobs, // Using completedJobs as a placeholder for reviewCount in matching UI
                                hourlyRate: 0, // Not available in RankedProvider, could be added
                                location: null,
                                isVerified: true,
                                isBestMatch: ranked.isBestMatch,
                                distanceKm: matching.status == MatchingStatus.locationDenied ? null : ranked.distanceKm,
                                onTap: () {},
                                onBookNow: () {},
                              ),
                            );
                          },
                          childCount: matching.rankedProviders.length,
                        ),
                      ),
                    );
                  }

                  // Default list (No category selected)
                  return _isLoading
                      ? const SliverFillRemaining(
                          child: LoadingWidget(message: 'Loading providers...'),
                        )
                      : _providers.isEmpty
                          ? const SliverFillRemaining(
                              child: Center(
                                child: Text(
                                  'No providers found',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.symmetric(horizontal: AppTheme.mdSpacing),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, index) {
                                    final provider = _providers[index];
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: AppTheme.mdSpacing),
                                      child: ServiceCard(
                                        name: provider.name,
                                        category: provider.category,
                                        imageUrl: provider.imageUrl,
                                        rating: provider.rating,
                                        reviewCount: provider.reviewCount,
                                        hourlyRate: provider.hourlyRate,
                                        location: provider.location,
                                        isVerified: provider.isVerified,
                                        onTap: () {},
                                        onBookNow: () {},
                                      ),
                                    );
                                  },
                                  childCount: _providers.length,
                                ),
                              ),
                            );
                },
              ),
              
              const SliverToBoxAdapter(
                child: SizedBox(height: AppTheme.xxlSpacing),
              ),
            ],
          ),
        ),
      ),
      
      // Voice Booking FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const VoiceBookingPage()),
          );
        },
        backgroundColor: AppTheme.accentOrange,
        icon: const Icon(Icons.mic),
        label: const Text('Voice Booking'),
      ),
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  final String name;
  final String category;
  final double rating;
  final String? imageUrl;
  final bool isVerified;
  final VoidCallback? onTap;

  const _FeaturedCard({
    required this.name,
    required this.category,
    required this.rating,
    this.imageUrl,
    this.isVerified = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
        child: Container(
          padding: const EdgeInsets.all(AppTheme.mdSpacing),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryBlue.withOpacity(0.1),
                AppTheme.primaryBlue.withOpacity(0.05),
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppTheme.primaryBlue.withOpacity(0.2),
                    backgroundImage: imageUrl != null ? NetworkImage(imageUrl!) : null,
                    child: imageUrl == null
                        ? const Icon(Icons.person, color: AppTheme.primaryBlue)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textPrimary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (isVerified)
                              const Icon(
                                Icons.verified,
                                color: AppTheme.secondaryTeal,
                                size: 18,
                              ),
                          ],
                        ),
                        Text(
                          category,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  CustomButton(
                    text: 'Book',
                    height: 36,
                    fontSize: 14,
                    onPressed: onTap,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
