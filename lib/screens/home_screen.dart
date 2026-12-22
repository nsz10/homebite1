import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/login_screen.dart';
import 'package:homebite/screens/welcome_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Temporary page shown after the authentication flow is complete.
class HomeScreen extends StatefulWidget {
  final String role;

  const HomeScreen({super.key, this.role = 'guest'});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Saved per role so a guest and a customer each see the question once.
  static const String _guestPromptKey = 'guest_location_prompt';
  static const String _customerPromptKey = 'customer_location_prompt';
  bool isLoggingOut = false;
  bool showLocationPrompt = false;
  bool askingLocation = false;

  bool get _isGuest => widget.role == 'guest';

  bool get _asksForDeviceLocation {
    return widget.role == 'customer' || widget.role == 'guest';
  }

  String get _promptKey {
    if (widget.role == 'customer') return _customerPromptKey;
    return _guestPromptKey;
  }

  String get _welcomeMessage {
    if (widget.role == 'customer') {
      return 'Welcome, Customer';
    }
    if (widget.role == 'business_owner') {
      return 'Welcome, Home Business';
    }
    if (widget.role == 'admin') {
      return 'Welcome, Admin';
    }
    return 'Welcome Guest';
  }

  @override
  void initState() {
    super.initState();
    _loadLocationPrompt();
  }

  Future<void> _loadLocationPrompt() async {
    if (!_asksForDeviceLocation) return;
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      // First entry for this role shows the question, even if the phone
      // already has a location permission from another app or account.
      if (prefs.getString(_promptKey) != null) return;
      if (!mounted) return;
      setState(() {
        showLocationPrompt = true;
      });
    } catch (error) {
      // Keep the home page usable if the device cannot check location.
    }
  }

  Future<void> _rememberChoice(String choice) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_promptKey, choice);
  }

  Future<void> _notAllow() async {
    await _rememberChoice('not_allow');
    if (!mounted) return;
    setState(() {
      showLocationPrompt = false;
    });
  }

  Future<void> _allowLocation() async {
    setState(() {
      askingLocation = true;
    });
    String choice = 'denied';
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      bool granted = permission == LocationPermission.always ||
          permission == LocationPermission.whileInUse;
      if (granted) {
        choice = 'allowed';
        try {
          await Geolocator.getCurrentPosition();
        } catch (error) {
          // Permission was granted. Browsing continues if a fix is unavailable.
        }
      }
    } catch (error) {
      choice = 'denied';
    }
    await _rememberChoice(choice);
    if (!mounted) return;
    setState(() {
      askingLocation = false;
      showLocationPrompt = false;
    });
  }

  void _backToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _logout() async {
    setState(() {
      isLoggingOut = true;
    });
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            if (showLocationPrompt) _locationPrompt(),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_welcomeMessage),
                    const SizedBox(height: 24),
                    if (_isGuest)
                      ElevatedButton(
                        onPressed: _backToLogin,
                        child: const Text('Back to Login'),
                      )
                    else
                      ElevatedButton(
                        onPressed: isLoggingOut ? null : _logout,
                        child: const Text('Log Out'),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationPrompt() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Allow to share your location?',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              TextButton(
                onPressed: askingLocation ? null : _allowLocation,
                child: Text(askingLocation ? 'Please wait...' : 'Allow'),
              ),
              TextButton(
                onPressed: askingLocation ? null : _notAllow,
                child: const Text('Not Allow'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
