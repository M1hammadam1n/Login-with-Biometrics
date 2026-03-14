import 'package:flutter_test/flutter_test.dart';

import 'package:test_auth/main.dart';
import 'package:test_auth/services/storage_service.dart';

class FakeSecureStorageClient implements SecureStorageClient {
  FakeSecureStorageClient({this.initialValue});

  String? initialValue;

  @override
  Future<void> delete({required String key}) async {
    initialValue = null;
  }

  @override
  Future<String?> read({required String key}) async {
    return initialValue;
  }

  @override
  Future<void> write({required String key, required String value}) async {
    initialValue = value;
  }
}

void main() {
  testWidgets('shows login screen when no token exists', (tester) async {
    final storageService = StorageService(client: FakeSecureStorageClient());

    await tester.pumpWidget(MyApp(storageService: storageService));
    await tester.pumpAndSettle();

    expect(find.text('Biometric Login'), findsOneWidget);
    expect(find.text('Login with Biometrics'), findsOneWidget);
  });
}
