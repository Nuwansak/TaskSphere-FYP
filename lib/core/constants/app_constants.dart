class AppConstants {
  // App Info
  static const String appName = 'TaskSphere';
  static const String appVersion = '1.0.0';
  
  // User Roles
  static const String roleCustomer = 'customer';
  static const String roleServiceProvider = 'service_provider';
  
  // Service Categories
  static const List<String> serviceCategories = [
    'Home Care',
    'Technician',
    'Beauticians',
    'Plumbing',
    'Care Taker',
    'Health Care',
  ];
  
  // Category Icons (Material Icons names)
  static const Map<String, String> categoryIcons = {
    'Home Care': 'elderly',
    'Technician': 'build',
    'Beauticians': 'face_retouching_natural',
    'Plumbing': 'plumbing',
    'Care Taker': 'volunteer_activism',
    'Health Care': 'health_and_safety',
  };
  
  // Accessibility
  static const double minTouchTargetSize = 48.0;
  static const double largeFontScale = 1.25;
  static const double normalFontScale = 1.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // Pagination
  static const int defaultPageSize = 20;
  
  // Booking Status
  static const String statusPending = 'pending';
  static const String statusAccepted = 'accepted';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';
  static const String statusCancelled = 'cancelled';
  
  // Verification Status
  static const String verificationPending = 'pending';
  static const String verificationVerified = 'verified';
  static const String verificationRejected = 'rejected';
}

