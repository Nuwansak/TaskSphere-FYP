import 'dart:async';
import 'dart:math';
import '../../core/constants/app_constants.dart';

// Mock Data Models
class MockServiceProvider {
  final String id;
  final String name;
  final String category;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final double hourlyRate;
  final String? location;
  final bool isVerified;
  final String? bio;
  final List<String> skills;

  MockServiceProvider({
    required this.id,
    required this.name,
    required this.category,
    this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.hourlyRate,
    this.location,
    this.isVerified = false,
    this.bio,
    this.skills = const [],
  });

  factory MockServiceProvider.fromJson(Map<String, dynamic> json) {
    return MockServiceProvider(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      imageUrl: json['imageUrl'],
      rating: (json['rating'] as num).toDouble(),
      reviewCount: json['reviewCount'],
      hourlyRate: (json['hourlyRate'] as num).toDouble(),
      location: json['location'],
      isVerified: json['isVerified'] ?? false,
      bio: json['bio'],
      skills: List<String>.from(json['skills'] ?? []),
    );
  }
}

class MockCategory {
  final String name;
  final String icon;
  final int providerCount;

  MockCategory({
    required this.name,
    required this.icon,
    required this.providerCount,
  });
}

// Mock API Client
class MockApiClient {
  static final MockApiClient _instance = MockApiClient._internal();
  factory MockApiClient() => _instance;
  MockApiClient._internal();

  final Random _random = Random();

  // Simulated delay to mimic network request
  Future<T> _simulateDelay<T>(T data, {int milliseconds = 800}) async {
    await Future.delayed(Duration(milliseconds: milliseconds));
    return data;
  }

  // Generate mock service providers
  List<MockServiceProvider> _generateProviders(int count) {
    final names = [
      'Nuwan Perera', 'Chamindi Silva', 'Rohan Dissanayake', 'Priya Fernando', 
      'Sunil Wickramasinghe', 'Nishantha De Silva', 'Malani Jayasinghe', 'Gayan Rathnayake',
      'Sashika Perera', 'Thushara Kumara', 'Dilini Fernando', 'Saman Wijesinghe',
      'Chandima Bandara', 'Lakshman Silva', 'Ruwani Perera', 'Asanka Jayawardena',
      'Nimalka Perera', 'Sanjaya Fernando', 'Kavindra Silva', 'Tharaka Kumara'
    ];
    
    final categories = AppConstants.serviceCategories;
    final locations = [
      'Colombo 01', 'Colombo 02', 'Colombo 03', 'Colombo 04', 'Colombo 05',
      'Kandy', 'Galle', 'Jaffna', 'Negombo', 'Anuradhapura'
    ];
    
    final bios = [
      'Experienced professional with over 10 years in the industry.',
      'Certified and reliable service provider.',
      'Customer satisfaction is my top priority.',
      'Professional service with attention to detail.',
      'Quality work at affordable prices.'
    ];

    return List.generate(count, (index) {
      final category = categories[index % categories.length];
      return MockServiceProvider(
        id: 'provider_$index',
        name: names[index % names.length],
        category: category,
        imageUrl: 'https://picsum.photos/seed/${index + 1}/200/200',
        rating: 3.5 + _random.nextDouble() * 1.5,
        reviewCount: _random.nextInt(200) + 10,
        hourlyRate: 500 + _random.nextDouble() * 2000,
        location: locations[index % locations.length],
        isVerified: _random.nextBool(),
        bio: bios[index % bios.length],
        skills: ['Skill 1', 'Skill 2', 'Skill 3'],
      );
    });
  }

  // Categories
  List<MockCategory> getCategories() {
    return AppConstants.serviceCategories.map((category) => MockCategory(
      name: category,
      icon: AppConstants.categoryIcons[category] ?? 'category',
      providerCount: 30 + (category.length * 5),
    )).toList();
  }

  // API Methods
  
  // Get all service providers
  Future<List<MockServiceProvider>> getServiceProviders({
    String? category,
    String? searchQuery,
    double? minRating,
    String? location,
    int page = 1,
    int limit = 20,
  }) async {
    var providers = _generateProviders(50);
    
    // Apply filters
    if (category != null && category.isNotEmpty) {
      providers = providers.where((p) => p.category == category).toList();
    }
    
    if (searchQuery != null && searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      providers = providers.where((p) => 
        p.name.toLowerCase().contains(query) || 
        p.category.toLowerCase().contains(query)
      ).toList();
    }
    
    if (minRating != null) {
      providers = providers.where((p) => p.rating >= minRating).toList();
    }
    
    if (location != null && location.isNotEmpty) {
      providers = providers.where((p) => p.location == location).toList();
    }
    
    // Pagination
    final start = (page - 1) * limit;
    final end = start + limit;
    if (start >= providers.length) return [];
    
    return _simulateDelay(
      providers.sublist(start, end > providers.length ? providers.length : end),
    );
  }

  // Get featured providers
  Future<List<MockServiceProvider>> getFeaturedProviders() async {
    final providers = _generateProviders(10);
    providers.sort((a, b) => b.rating.compareTo(a.rating));
    return _simulateDelay(providers.take(5).toList(), milliseconds: 600);
  }

  // Get provider by ID
  Future<MockServiceProvider?> getProviderById(String id) async {
    final providers = _generateProviders(50);
    final provider = providers.firstWhere(
      (p) => p.id == id,
      orElse: () => providers.first,
    );
    return _simulateDelay(provider, milliseconds: 500);
  }

  // Search providers
  Future<List<MockServiceProvider>> searchProviders(String query) async {
    return getServiceProviders(searchQuery: query);
  }

  // Mock Login
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    // Simple mock validation
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }
    
    return {
      'success': true,
      'token': 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
      'user': {
        'id': 'user_001',
        'name': 'Test User',
        'email': email,
        'role': 'customer',
        'phone': '+94771234567',
      }
    };
  }

  // Mock Voice Processing
  Future<Map<String, dynamic>> processVoiceCommand(String audioPath) async {
    await Future.delayed(const Duration(seconds: 2));
    
    // Mock intent detection
    final intents = [
      {'intent': 'book_service', 'service': 'plumbing', 'confidence': 0.95},
      {'intent': 'book_service', 'service': 'cleaning', 'confidence': 0.88},
      {'intent': 'search_provider', 'service': 'electrician', 'confidence': 0.92},
      {'intent': 'check_booking', 'service': null, 'confidence': 0.85},
    ];
    
    return {
      'success': true,
      'transcript': 'I need a plumber for my kitchen',
      'intent': intents[_random.nextInt(intents.length)],
      'entities': {
        'service_type': 'plumbing',
        'location': 'kitchen',
      }
    };
  }

  // Mock Booking
  Future<Map<String, dynamic>> createBooking({
    required String providerId,
    required DateTime dateTime,
    required String notes,
  }) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return {
      'success': true,
      'booking_id': 'booking_${DateTime.now().millisecondsSinceEpoch}',
      'status': 'pending',
      'provider_id': providerId,
      'scheduled_time': dateTime.toIso8601String(),
      'notes': notes,
      'total_amount': 2500.0,
    };
  }

  // Mock Verification Upload
  Future<Map<String, dynamic>> uploadCertificate(String filePath) async {
    await Future.delayed(const Duration(seconds: 2));
    
    return {
      'success': true,
      'certificate_id': 'cert_${DateTime.now().millisecondsSinceEpoch}',
      'status': 'pending',
      'message': 'Certificate uploaded successfully. Verification in progress.',
    };
  }

  // Mock Health Data
  Future<Map<String, dynamic>> getHealthData() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    return {
      'connected': true,
      'device': 'Fitbit Charge 5',
      'heart_rate': 72 + _random.nextInt(20),
      'steps': 5000 + _random.nextInt(5000),
      'sleep_hours': 6.0 + _random.nextDouble() * 3,
      'calories': 1500 + _random.nextInt(1000),
      'blood_pressure': {
        'systolic': 110 + _random.nextInt(30),
        'diastolic': 70 + _random.nextInt(15),
      },
      'last_sync': DateTime.now().toIso8601String(),
    };
  }
}

