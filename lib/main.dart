import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/backend/backend_service_locator.dart';
import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'features/bookings/domain/repositories/booking_repository.dart';
import 'features/auth/presentation/bloc/auth_provider.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/providers/domain/repositories/provider_repository.dart';
import 'features/verification/domain/repositories/verification_repository.dart';

import 'features/health_dashboard/presentation/pages/health_dashboard_page.dart';
import 'features/voice_booking/presentation/pages/voice_booking_page.dart';
import 'features/verification/presentation/pages/document_upload_page.dart';
import 'features/verification/presentation/bloc/verification_provider.dart';
import 'features/analytics/presentation/pages/analytics_dashboard_page.dart';
import 'package:task_spere/features/analytics/presentation/bloc/analytics_provider.dart';
import 'package:task_spere/features/notifications/presentation/bloc/notification_provider.dart';
import 'features/customer/presentation/pages/customer_bookings_page.dart';
import 'features/customer/presentation/pages/customer_home_page.dart';
import 'features/customer/presentation/pages/customer_profile_page.dart';
import 'features/worker/presentation/pages/worker_bookings_page.dart';
import 'features/worker/presentation/pages/worker_profile_dashboard_page.dart';
import 'features/worker/presentation/pages/worker_service_cards_page.dart';
import 'core/backend/matching_service.dart';
import 'core/backend/voice_service.dart';
import 'features/home/presentation/bloc/matching_provider.dart';
import 'features/voice_booking/presentation/bloc/voice_booking_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final backend = BackendServiceLocator.bootstrap(
    mode: BackendMode.firebase,
  );
  runApp(TaskSphereApp(backend: backend));
}

class TaskSphereApp extends StatelessWidget {
  final BackendServiceLocator backend;

  const TaskSphereApp({super.key, required this.backend});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(authRepository: backend.authRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => VerificationProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => AnalyticsProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => NotificationProvider(),
        ),
        Provider<ProviderRepository>.value(value: backend.providerRepository),
        Provider<BookingRepository>.value(value: backend.bookingRepository),
        Provider<VerificationRepository>.value(
          value: backend.verificationRepository,
        ),
        ChangeNotifierProvider(
          create: (_) => MatchingProvider(
            matchingService: MatchingService(),
          ),
        ),
        ChangeNotifierProxyProvider<MatchingProvider, VoiceBookingProvider>(
          create: (context) => VoiceBookingProvider(
            voiceService: VoiceService(),
            matchingProvider: context.read<MatchingProvider>(),
          ),
          update: (context, matching, previous) =>
              previous ??
              VoiceBookingProvider(
                voiceService: VoiceService(),
                matchingProvider: matching,
              ),
        ),
      ],
      child: MaterialApp(
        title: 'TaskSphere',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        if (authProvider.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (authProvider.isAuthenticated) {
          return authProvider.user?.isAdmin ?? false
              ? const AnalyticsDashboardPage()
              : authProvider.user?.isCustomer ?? false
                  ? const CustomerNavigationPage()
                  : const WorkerNavigationPage();
        }

        return const LoginPage();
      },
    );
  }
}



class WorkerNavigationPage extends StatefulWidget {
  const WorkerNavigationPage({super.key});

  @override
  State<WorkerNavigationPage> createState() => _WorkerNavigationPageState();
}

class _WorkerNavigationPageState extends State<WorkerNavigationPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final isVerified = user?.isVerified ?? false;

    // If not verified, only show the profile dashboard
    final List<Widget> pages = isVerified
        ? [
            const WorkerServiceCardsPage(),
            const WorkerBookingsPage(),
            const HealthDashboardPage(),
            const WorkerProfileDashboardPage(),
          ]
        : [
            const WorkerProfileDashboardPage(),
          ];

    return Scaffold(
      body: IndexedStack(
        index: isVerified ? _currentIndex : 0,
        children: pages,
      ),
      bottomNavigationBar: isVerified
          ? NavigationBar(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Services',
                ),
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: 'Bookings',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_outline),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Health',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            )
          : null, // Hide bottom nav if not verified to force focus on Profile/Verification
    );
  }
}

class CustomerNavigationPage extends StatefulWidget {
  const CustomerNavigationPage({super.key});

  @override
  State<CustomerNavigationPage> createState() => CustomerNavigationPageState();
}

class CustomerNavigationPageState extends State<CustomerNavigationPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = const [
    CustomerHomePage(),
    CustomerBookingsPage(),
    VoiceBookingPage(),
    CustomerProfilePage(),
  ];

  /// Switch to a specific tab from anywhere (e.g., after voice booking confirms)
  void switchToTab(int index) {
    if (mounted) setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Find Workers',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.mic_outlined),
            selectedIcon: Icon(Icons.mic),
            label: 'Voice',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
