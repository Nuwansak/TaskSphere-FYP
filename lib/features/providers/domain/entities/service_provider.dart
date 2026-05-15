class ServiceProvider {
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
  final String? workerUserId;
  final String? providerName;
  final String? coverage;
  final List<String> galleryImageUrls;

  const ServiceProvider({
    required this.id,
    required this.name,
    required this.category,
    this.imageUrl,
    required this.rating,
    required this.reviewCount,
    required this.hourlyRate,
    this.location,
    required this.isVerified,
    this.bio,
    this.skills = const [],
    this.workerUserId,
    this.providerName,
    this.coverage,
    this.galleryImageUrls = const [],
  });

  ServiceProvider copyWith({
    String? id,
    String? name,
    String? category,
    String? imageUrl,
    double? rating,
    int? reviewCount,
    double? hourlyRate,
    String? location,
    bool? isVerified,
    String? bio,
    List<String>? skills,
    String? workerUserId,
    String? providerName,
    String? coverage,
    List<String>? galleryImageUrls,
  }) {
    return ServiceProvider(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      location: location ?? this.location,
      isVerified: isVerified ?? this.isVerified,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      workerUserId: workerUserId ?? this.workerUserId,
      providerName: providerName ?? this.providerName,
      coverage: coverage ?? this.coverage,
      galleryImageUrls: galleryImageUrls ?? this.galleryImageUrls,
    );
  }
}
