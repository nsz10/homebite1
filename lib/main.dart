import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/firebase_options.dart';
import 'package:homebite/screens/home_screen.dart';
import 'package:homebite/screens/login_screen.dart';
import 'package:homebite/screens/verify_email_screen.dart';
import 'package:homebite/screens/welcome_screen.dart';
import 'package:homebite/services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
    // Ensures that Flutter widgets are initialized before running asynchronous code.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const HomeBiteApp());
}

class HomeBiteApp extends StatelessWidget {
  const HomeBiteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HomeBite',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
          surface: AppColors.background,
        ),
      ),
      home: const StartScreen(),
    );
  }
}

// Opens the right page if someone is already logged in.
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  late Future<Widget> startPage;

  @override
  void initState() {
    super.initState();
    startPage = _choosePage();
  }

  Future<Widget> _choosePage() async {
    AuthService auth = AuthService();
    try {
      AppUser? user = await auth.getLoggedInUser();
      if (user == null) {
        return const WelcomeScreen();
      }
      if (user.role == 'customer') {
        if (!auth.isEmailVerified) {
          return const VerifyEmailScreen();
        }
        return const HomeScreen(role: 'customer');
      }
      if (user.role == 'business_owner') {
        String? statusMessage = AuthService.businessOwnerStatusMessage(
          user.role,
          user.status,
        );
        if (statusMessage != null) {
          await auth.logout();
          return LoginScreen(statusMessage: statusMessage);
        }
        if (!auth.isEmailVerified) {
          return const VerifyEmailScreen(forBusinessOwner: true);
        }
        return const HomeScreen(role: 'business_owner');
      }
      if (user.role == 'admin') {
        return const HomeScreen(role: 'admin');
      }
      await auth.logout();
    } catch (error) {
      return const WelcomeScreen();
    }
    return const WelcomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: startPage,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (snapshot.data == null) {
          return const WelcomeScreen();
        }
        return snapshot.data!;
      },
    );
  }
}
