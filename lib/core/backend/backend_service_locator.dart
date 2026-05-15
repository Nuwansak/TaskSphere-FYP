import '../../features/auth/data/datasources/auth_data_source.dart';
import '../../features/auth/data/datasources/firebase_auth_data_source.dart';
import '../../features/auth/data/datasources/mock_auth_data_source.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/bookings/data/datasources/booking_data_source.dart';
import '../../features/bookings/data/datasources/firebase_booking_data_source.dart';
import '../../features/bookings/data/datasources/mock_booking_data_source.dart';
import '../../features/bookings/data/repositories/booking_repository_impl.dart';
import '../../features/bookings/domain/repositories/booking_repository.dart';
import '../../features/providers/data/datasources/firebase_provider_data_source.dart';
import '../../features/providers/data/datasources/mock_provider_data_source.dart';
import '../../features/providers/data/datasources/provider_data_source.dart';
import '../../features/providers/data/repositories/provider_repository_impl.dart';
import '../../features/providers/domain/repositories/provider_repository.dart';
import '../../features/verification/data/datasources/firebase_verification_data_source.dart';
import '../../features/verification/data/datasources/mock_verification_data_source.dart';
import '../../features/verification/data/datasources/verification_data_source.dart';
import '../../features/verification/data/repositories/verification_repository_impl.dart';
import '../../features/verification/domain/repositories/verification_repository.dart';
import 'database/database_client.dart';
import 'database/firebase_database_client.dart';
import 'database/firebase_database_client_placeholder.dart';

enum BackendMode {
  mock,
  firebase,
}

class BackendServiceLocator {
  final BackendMode mode;

  late final DatabaseClient databaseClient;
  late final AuthDataSource authDataSource;
  late final AuthRepository authRepository;
  late final ProviderDataSource providerDataSource;
  late final ProviderRepository providerRepository;
  late final BookingDataSource bookingDataSource;
  late final BookingRepository bookingRepository;
  late final VerificationDataSource verificationDataSource;
  late final VerificationRepository verificationRepository;

  BackendServiceLocator._({required this.mode}) {
    databaseClient = switch (mode) {
      BackendMode.mock => const FirebaseDatabaseClientPlaceholder(),
      BackendMode.firebase => FirebaseDatabaseClient(),
    };

    authDataSource = switch (mode) {
      BackendMode.mock => MockAuthDataSource(),
      BackendMode.firebase => FirebaseAuthDataSource(),
    };

    authRepository = AuthRepositoryImpl(dataSource: authDataSource);

    providerDataSource = switch (mode) {
      BackendMode.mock => MockProviderDataSource(),
      BackendMode.firebase => FirebaseProviderDataSource(),
    };
    providerRepository = ProviderRepositoryImpl(dataSource: providerDataSource);

    bookingDataSource = switch (mode) {
      BackendMode.mock => MockBookingDataSource(),
      BackendMode.firebase => FirebaseBookingDataSource(),
    };
    bookingRepository = BookingRepositoryImpl(dataSource: bookingDataSource);

    verificationDataSource = switch (mode) {
      BackendMode.mock => MockVerificationDataSource(),
      BackendMode.firebase => FirebaseVerificationDataSource(),
    };
    verificationRepository = VerificationRepositoryImpl(
      dataSource: verificationDataSource,
    );
  }

  factory BackendServiceLocator.bootstrap({
    BackendMode mode = BackendMode.mock,
  }) {
    return BackendServiceLocator._(mode: mode);
  }
}
