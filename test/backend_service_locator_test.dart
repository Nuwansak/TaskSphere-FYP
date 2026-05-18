import 'package:flutter_test/flutter_test.dart';
import 'package:task_spere/core/backend/backend_service_locator.dart';
import 'package:task_spere/core/backend/database/firebase_database_client_placeholder.dart';
import 'package:task_spere/features/auth/data/datasources/mock_auth_data_source.dart';
import 'package:task_spere/features/bookings/data/datasources/mock_booking_data_source.dart';
import 'package:task_spere/features/providers/data/datasources/mock_provider_data_source.dart';
import 'package:task_spere/features/verification/data/datasources/mock_verification_data_source.dart';

void main() {
  group('BackendServiceLocator', () {
    test('returns mock implementations when mode is mock', () {
      final locator = BackendServiceLocator.bootstrap(mode: BackendMode.mock);

      expect(locator.mode, BackendMode.mock);
      expect(locator.databaseClient, isA<FirebaseDatabaseClientPlaceholder>());
      expect(locator.authDataSource, isA<MockAuthDataSource>());
      expect(locator.providerDataSource, isA<MockProviderDataSource>());
      expect(locator.bookingDataSource, isA<MockBookingDataSource>());
      expect(locator.verificationDataSource, isA<MockVerificationDataSource>());
    });
  });
}
