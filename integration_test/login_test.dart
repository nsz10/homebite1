import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:homebite/firebase_options.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // Connect this test to the local Firebase emulator, not the real project.
  setUpAll(() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.android);
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  });

  // Test successful login
  test('login succeeds with the correct email and password', () async {
    AuthService auth = AuthService();
    String email = 'login${DateTime.now().millisecondsSinceEpoch}@example.com';
    String password = 'Home1!a';

    await auth.registerCustomer(
      fullName: 'Sara Ali',
      email: email,
      phone: '91234567',
      password: password,
    );
    await auth.logout();

    AppUser user = await auth.login(email, password);

    expect(user.email, email);
    expect(user.role, 'customer');
    await auth.logout();
  });

  // Test failed login
  test('login fails with the wrong password', () async {
    AuthService auth = AuthService();
    String email =
        'wrongpass${DateTime.now().millisecondsSinceEpoch}@example.com';

    await auth.registerCustomer(
      fullName: 'Sara Ali',
      email: email,
      phone: '91234567',
      password: 'Home1!a',
    );
    await auth.logout();

    bool loggedIn = false;
    try {
      await auth.login(email, 'Wrong1!a');
      loggedIn = true;
    } catch (error) {
      loggedIn = false;
    }

    expect(loggedIn, false);
  });
}
