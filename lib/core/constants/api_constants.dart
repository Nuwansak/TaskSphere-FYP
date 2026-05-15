class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://api.tasksphere.com';
  static const String pythonApiUrl = 'https://api.tasksphere.com/python';
  
  // API Endpoints
  // Auth
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String logoutEndpoint = '/auth/logout';
  static const String forgotPasswordEndpoint = '/auth/forgot-password';
  
  // Users
  static const String usersEndpoint = '/users';
  static const String profileEndpoint = '/users/profile';
  static const String updateProfileEndpoint = '/users/update-profile';
  
  // Services
  static const String servicesEndpoint = '/services';
  static const String categoriesEndpoint = '/services/categories';
  static const String searchServicesEndpoint = '/services/search';
  static const String featuredServicesEndpoint = '/services/featured';
  
  // Providers
  static const String providersEndpoint = '/providers';
  static const String providerDetailsEndpoint = '/providers/details';
  static const String providerAvailabilityEndpoint = '/providers/availability';
  
  // Bookings
  static const String bookingsEndpoint = '/bookings';
  static const String createBookingEndpoint = '/bookings/create';
  static const String updateBookingEndpoint = '/bookings/update';
  static const String cancelBookingEndpoint = '/bookings/cancel';
  
  // Verification
  static const String uploadCertificateEndpoint = '/verification/upload';
  static const String verifyCertificateEndpoint = '/verification/verify';
  static const String verificationStatusEndpoint = '/verification/status';
  
  // Voice
  static const String voiceProcessEndpoint = '/voice/process';
  static const String voiceBookingEndpoint = '/voice/booking';
  
  // Health
  static const String healthConnectEndpoint = '/health/connect';
  static const String healthDataEndpoint = '/health/data';
  static const String healthMetricsEndpoint = '/health/metrics';
  
  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  
  // Headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
}

