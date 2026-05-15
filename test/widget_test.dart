import 'package:flutter_test/flutter_test.dart';
import 'package:task_spere/core/backend/backend_service_locator.dart';
import 'package:task_spere/main.dart';

void main() {
  testWidgets('App starts and shows auth flow', (tester) async {
    final backend = BackendServiceLocator.bootstrap(mode: BackendMode.mock);

    await tester.pumpWidget(TaskSphereApp(backend: backend));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
