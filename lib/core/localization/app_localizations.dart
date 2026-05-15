import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': _enStrings,
    'si': _siStrings,
    'ta': _taStrings,
  };

  String get(String key) {
    return _localizedValues[locale.languageCode]?[key] ?? key;
  }

  // Common strings
  String get appName => get('app_name');
  String get welcome => get('welcome');
  String get getStarted => get('get_started');
  String get login => get('login');
  String get logout => get('logout');
  String get register => get('register');
  String get email => get('email');
  String get password => get('password');
  String get confirmPassword => get('confirm_password');
  String get name => get('name');
  String get phone => get('phone');
  String get address => get('address');
  String get search => get('search');
  String get cancel => get('cancel');
  String get confirm => get('confirm');
  String get save => get('save');
  String get edit => get('edit');
  String get delete => get('delete');
  String get loading => get('loading');
  String get error => get('error');
  String get success => get('success');
  String get retry => get('retry');
  String get noData => get('no_data');
  
  // Auth strings
  String get loginTitle => get('login_title');
  String get loginSubtitle => get('login_subtitle');
  String get dontHaveAccount => get('dont_have_account');
  String get alreadyHaveAccount => get('already_have_account');
  String get forgotPassword => get('forgot_password');
  String get orContinueWith => get('or_continue_with');
  
  // Role selection
  String get selectRole => get('select_role');
  String get customer => get('customer');
  String get serviceProvider => get('service_provider');
  String get customerDesc => get('customer_desc');
  String get serviceProviderDesc => get('service_provider_desc');
  
  // Home
  String get home => get('home');
  String get categories => get('categories');
  String get featured => get('featured');
  String get nearby => get('nearby');
  String get topRated => get('top_rated');
  
  // Services
  String get services => get('services');
  String get bookNow => get('book_now');
  String get viewDetails => get('view_details');
  String get rating => get('rating');
  String get reviews => get('reviews');
  String get price => get('price');
  String get perHour => get('per_hour');
  
  // Booking
  String get booking => get('booking');
  String get myBookings => get('my_bookings');
  String get pending => get('pending');
  String get accepted => get('accepted');
  String get inProgress => get('in_progress');
  String get completed => get('completed');
  String get cancelled => get('cancelled');
  String get selectDate => get('select_date');
  String get selectTime => get('select_time');
  String get bookingConfirmed => get('booking_confirmed');
  String get bookingFailed => get('booking_failed');
  
  // Verification
  String get verification => get('verification');
  String get verified => get('verified');
  String get pendingVerification => get('pending_verification');
  String get uploadCertificate => get('upload_certificate');
  String get verificationInProgress => get('verification_in_progress');
  String get qrCode => get('qr_code');
  
  // Health Dashboard
  String get healthDashboard => get('health_dashboard');
  String get heartRate => get('heart_rate');
  String get bloodPressure => get('blood_pressure');
  String get steps => get('steps');
  String get sleep => get('sleep');
  String get calories => get('calories');
  String get connectDevice => get('connect_device');
  String get emergencyContact => get('emergency_contact');
  
  // Voice Booking
  String get voiceBooking => get('voice_booking');
  String get tapToSpeak => get('tap_to_speak');
  String get listening => get('listening');
  String get processing => get('processing');
  String get voiceCommand => get('voice_command');
  
  // Accessibility
  String get accessibility => get('accessibility');
  String get highContrast => get('high_contrast');
  String get largeText => get('large_text');
  String get voiceAssistance => get('voice_assistance');
  
  // Settings
  String get settings => get('settings');
  String get language => get('language');
  String get notifications => get('notifications');
  String get privacy => get('privacy');
  String get terms => get('terms');
  String get about => get('about');
  String get version => get('version');
  
  // Error messages
  String get networkError => get('network_error');
  String get serverError => get('server_error');
  String get unknownError => get('unknown_error');
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'si', 'ta'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

// English Strings
const Map<String, String> _enStrings = {
  'app_name': 'TaskSphere',
  'welcome': 'Welcome to TaskSphere',
  'get_started': 'Get Started',
  'login': 'Login',
  'logout': 'Logout',
  'register': 'Register',
  'email': 'Email',
  'password': 'Password',
  'confirm_password': 'Confirm Password',
  'name': 'Name',
  'phone': 'Phone',
  'address': 'Address',
  'search': 'Search',
  'cancel': 'Cancel',
  'confirm': 'Confirm',
  'save': 'Save',
  'edit': 'Edit',
  'delete': 'Delete',
  'loading': 'Loading...',
  'error': 'Error',
  'success': 'Success',
  'retry': 'Retry',
  'no_data': 'No data available',
  'login_title': 'Welcome Back',
  'login_subtitle': 'Sign in to continue',
  'dont_have_account': "Don't have an account?",
  'already_have_account': 'Already have an account?',
  'forgot_password': 'Forgot Password?',
  'or_continue_with': 'Or continue with',
  'select_role': 'Select Your Role',
  'customer': 'Customer',
  'service_provider': 'Service Provider',
  'customer_desc': 'Book services from verified professionals',
  'service_provider_desc': 'Offer your services and earn',
  'home': 'Home',
  'categories': 'Categories',
  'featured': 'Featured',
  'nearby': 'Nearby',
  'top_rated': 'Top Rated',
  'services': 'Services',
  'book_now': 'Book Now',
  'view_details': 'View Details',
  'rating': 'Rating',
  'reviews': 'Reviews',
  'price': 'Price',
  'per_hour': 'per hour',
  'booking': 'Booking',
  'my_bookings': 'My Bookings',
  'pending': 'Pending',
  'accepted': 'Accepted',
  'in_progress': 'In Progress',
  'completed': 'Completed',
  'cancelled': 'Cancelled',
  'select_date': 'Select Date',
  'select_time': 'Select Time',
  'booking_confirmed': 'Booking Confirmed!',
  'booking_failed': 'Booking Failed',
  'verification': 'Verification',
  'verified': 'Verified',
  'pending_verification': 'Pending Verification',
  'upload_certificate': 'Upload Certificate',
  'verification_in_progress': 'Verification in Progress',
  'qr_code': 'QR Code',
  'health_dashboard': 'Health Dashboard',
  'heart_rate': 'Heart Rate',
  'blood_pressure': 'Blood Pressure',
  'steps': 'Steps',
  'sleep': 'Sleep',
  'calories': 'Calories',
  'connect_device': 'Connect Device',
  'emergency_contact': 'Emergency Contact',
  'voice_booking': 'Voice Booking',
  'tap_to_speak': 'Tap to Speak',
  'listening': 'Listening...',
  'processing': 'Processing...',
  'voice_command': 'Voice Command',
  'accessibility': 'Accessibility',
  'high_contrast': 'High Contrast',
  'large_text': 'Large Text',
  'voice_assistance': 'Voice Assistance',
  'settings': 'Settings',
  'language': 'Language',
  'notifications': 'Notifications',
  'privacy': 'Privacy',
  'terms': 'Terms & Conditions',
  'about': 'About',
  'version': 'Version',
  'network_error': 'Network error. Please check your connection.',
  'server_error': 'Server error. Please try again later.',
  'unknown_error': 'An unknown error occurred.',
};

// Sinhala Strings
const Map<String, String> _siStrings = {
  'app_name': 'ටාස් ස්피යර්',
  'welcome': 'ටාස් ස්පියර්ට සාදරයෙන් පිළිගනිමු',
  'get_started': 'පටන් ගන්න',
  'login': 'පිවිසෙන්න',
  'logout': 'පිටවෙන්න',
  'register': 'ලියාපදිංචි වන්න',
  'email': 'ඊමේල්',
  'password': 'මුරපාරය',
  'confirm_password': 'මුරපාරය තහවුරු කරන්න',
  'name': 'නම',
  'phone': 'දුරකථනය',
  'address': 'ලිපිනය',
  'search': 'සොයන්න',
  'cancel': 'අවලංගු කරන්න',
  'confirm': 'තහවුරු කරන්න',
  'save': 'සුරකින්න',
  'edit': 'සංස්කරණය කරන්න',
  'delete': 'මකන්න',
  'loading': 'පූරණය වෙමින්...',
  'error': 'දෝෂයකි',
  'success': 'සාර්ථකයි',
  'retry': 'නැවත උත්සාහ කරන්න',
  'no_data': 'දත්ත නැත',
  'login_title': 'ආයෙත් සාදරයෙන් පිළිගනිමු',
  'login_subtitle': 'ඉදිරියට යාමට පිවිසෙන්න',
  'dont_have_account': 'ගිණුමක් නැද්ද?',
  'already_have_account': 'දැනටමත් ගිණුමක් තියෙන්නේද?',
  'forgot_password': 'මුරපාරය අමතක වුණාද?',
  'or_continue_with': 'හෝ මෙයෙන් ඉදිරියට',
  'select_role': 'ඔබේ භූමිකාව තෝරන්න',
  'customer': 'පාරිභෝකාව',
  'service_provider': 'සේවා සපයන්නා',
  'customer_desc': 'සත්‍යාපනය කළ වෘත්තීයකරුවන්ගෙන් සේවා ලබා ගන්න',
  'service_provider_desc': 'ඔබේ සේවා ලබා දෙන්න',
  'home': 'මුල් පිටුව',
  'categories': 'කාණ්ඩ',
  'featured': 'උපසපන',
  'nearby': 'අසල',
  'top_rated': 'ඉහළම ඇගයීම්',
  'services': 'සේවා',
  'book_now': 'දැන්  пробил',
  'view_details': 'විස්තර බලන්න',
  'rating': 'ඇගයීම',
  'reviews': 'විචාර',
  'price': 'මිල',
  'per_hour': 'පැයට',
  'booking': 'පොරොත්තු සටහන',
  'my_bookings': 'මගේ පොරොත්තු සටහන්',
  'pending': 'රැඳී පවතී',
  'accepted': 'පිළිගනු ලැබේ',
  'in_progress': 'ක්‍රියාත්මක වෙමින්',
  'completed': 'සම්පූර්ණ වුණා',
  'cancelled': 'අවලංගු කළා',
  'select_date': 'දිනය තෝරන්න',
  'select_time': 'වේලාව තෝරන්න',
  'booking_confirmed': 'පොරොත්තු සටහන තහවුරු කළා!',
  'booking_failed': 'පොරොත්තු සටහන අසාර්ථකයි',
  'verification': 'සත්‍යාපනය',
  'verified': 'සත්‍යාපනය කළ',
  'pending_verification': 'සත්‍යාපනය රැඳී පවතී',
  'upload_certificate': 'සහතිකය උඩුගත කරන්න',
  'verification_in_progress': 'සත්‍යාපනය ක්‍රියාත්මක වෙමින්',
  'qr_code': 'QR කේතය',
  'health_dashboard': 'සෞඛ්‍ය උපකරණ පුවරුව',
  'heart_rate': 'හදවත් ස්ථානය',
  'blood_pressure': 'රුධිර පීඩනය',
  'steps': 'පියවරු',
  'sleep': 'නින්ද',
  'calories': 'කැලරි',
  'connect_device': 'උපකරණය සම්බන්ධ කරන්න',
  'emergency_contact': 'හදිසි සබඳතාවය',
  'voice_booking': 'හඬ පොරොත්තු සටහන',
  'tap_to_speak': 'කතා කිරීමට ඔබන්න',
  'listening': ' слушает...',
  'processing': 'සැකසෙමින්...',
  'voice_command': 'හඩ අණ',
  'accessibility': 'ප්‍රවේශයිතභාවය',
  'high_contrast': '�දිරිපෙළපොත් අධික',
  'large_text': 'විශාල අකුරු',
  'voice_assistance': 'හඩ සහාය',
  'settings': 'සැකසීම්',
  'language': 'භාෂාව',
  'notifications': 'දැනුම් දීම්',
  'privacy': 'පෞද්ගලිකත්වය',
  'terms': 'නියම සහ කොන්දේසි',
  'about': 'පිළිබඳ',
  'version': 'වෙළුම',
  'network_error': 'ජාල දෝෂයකි. කරුණාකර ඔබේ සම්බන්ධතාවය පරීක්ෂා කරන්න.',
  'server_error': 'සේවාදායක දෝෂයකි. කරුණාකර පසුව උත්සාහ කරන්න.',
  'unknown_error': 'නොදන්නා දෝෂයක් සිදු වුණා.',
};

// Tamil Strings
const Map<String, String> _taStrings = {
  'app_name': 'டாஸ்க் ஸ்பியர்',
  'welcome': 'டாஸ்க் ஸ்பியருக்கு வரவேற்கிறோம்',
  'get_started': 'தொடங்குங்கள்',
  'login': 'உள்நுழைய',
  'logout': 'வெளியேற',
  'register': 'பதிவுசெய்',
  'email': 'மின்னஞ்சல்',
  'password': 'கடவுச்சொல்',
  'confirm_password': 'கடவுச்சொல்லை உறுதிப்படுத்து',
  'name': 'பெயர்',
  'phone': 'தொலைபேசி',
  'address': 'முகவரி',
  'search': 'தேடு',
  'cancel': 'ரத்து',
  'confirm': 'உறுதிப்படுத்து',
  'save': 'சேமி',
  'edit': 'திருத்து',
  'delete': 'நீக்கு',
  'loading': 'ஏற்றுகிறது...',
  'error': 'பிழை',
  'success': 'வெற்றி',
  'retry': 'மீண்டும் முயற்சி',
  'no_data': 'தரவு இல்லை',
  'login_title': 'மீண்டும் வரவேற்கிறோம்',
  'login_subtitle': 'தொடர்வதற்கு உள்நுழைய',
  'dont_have_account': 'கணக்கு இல்லையா?',
  'already_have_account': 'ஏற்கனவே கணக்கு உள்ளதா?',
  'forgot_password': 'கடவுச்சொல் மறந்துவிட்டதா?',
  'or_continue_with': 'அல்லது இதுடன் தொடர',
  'select_role': 'உங்கள் பாத்திரத்தைத் தேர்ந்தெடுக்கவும்',
  'customer': 'வாடகைக்காரர்',
  'service_provider': 'சேவை வழங்குநர்',
  'customer_desc': 'சரிபார்க்கப்பட்ட நிபுணர்களிடமிருந்து சேவைகளைப் பெறுங்கள்',
  'service_provider_desc': 'உங்கள் சேவைகளை வழங்கி வாழ்வதற்கு',
  'home': 'முகப்பு',
  'categories': 'வகைகள்',
  'featured': 'சிறப்பு',
  'nearby': 'அருகில்',
  'top_rated': 'முதல் மதிப்பு',
  'services': 'சேவைகள்',
  'book_now': 'இப்போது முன்பதிவு',
  'view_details': 'விவரங்களைக் காண்க',
  'rating': 'மதிப்பீடு',
  'reviews': 'மதிப்புரைகள்',
  'price': 'விலை',
  'per_hour': 'மணிநேரம்',
  'booking': 'முன்பதிவு',
  'my_bookings': 'என் முன்பதிவுகள்',
  'pending': 'நிலுவையில்',
  'accepted': 'ஏற்கப்பட்டது',
  'in_progress': 'செயல்பாட்டில்',
  'completed': 'முடிந்தது',
  'cancelled': 'ரத்து',
  'select_date': 'தேதியைத் தேர்ந்தெடுக்கவும்',
  'select_time': 'நேரத்தைத் தேர்ந்தெடுக்கவும்',
  'booking_confirmed': 'முன்பதிவு உறுதிப்படுத்தப்பட்டது!',
  'booking_failed': 'முன்பதிவு தோல்வி',
  'verification': 'சரிபார்ப்பு',
  'verified': 'சரிபார்க்கப்பட்டது',
  'pending_verification': 'சரிபார்ப்பு நிலுவையில்',
  'upload_certificate': 'சான்றிதழைப் பதிவேற்றவும்',
  'verification_in_progress': 'சரிபார்ப்பு நடந்து கொண்டிருக்கிறது',
  'qr_code': 'QR குறியீடு',
  'health_dashboard': 'ஆரோக்கிய டாஷ்போர்டு',
  'heart_rate': 'இதயத் துடிப்பு',
  'blood_pressure': 'இரத்த அழுத்தம்',
  'steps': 'அடி',
  'sleep': 'தூக்கம்',
  'calories': 'கலோரிகள்',
  'connect_device': 'சாதனத்தை இணைக்கவும்',
  'emergency_contact': 'அவசர தொடர்பு',
  'voice_booking': 'குரல் முன்பதிவு',
  'tap_to_speak': 'பேச டாப் செய்யவும்',
  'listening': 'கேட்கிறது...',
  'processing': 'செயலாக்குகிறது...',
  'voice_command': 'குரல் கட்டளை',
  'accessibility': 'அணுகுதல்',
  'high_contrast': 'உயர் முரண்பாடு',
  'large_text': 'பெரிய உரை',
  'voice_assistance': 'குரல் உதவி',
  'settings': 'அமைப்புகள்',
  'language': 'மொழி',
  'notifications': 'அறிவிப்புகள்',
  'privacy': 'தனியுரிமை',
  'terms': 'விதிமுறைகள்',
  'about': 'பற்றி',
  'version': 'பதிப்பு',
  'network_error': 'பிணைய பிழை. உங்கள் இணைப்பைச் சரிபார்க்கவும்.',
  'server_error': 'சர்வர் பிழை. பின்னர் முயற்சி செய்க.',
  'unknown_error': 'ஒரு தெரியாத பிழை ஏற்பட்டது.',
};

