import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/forgot_password_screen.dart';
import 'package:homebite/screens/home_screen.dart';
import 'package:homebite/screens/register_type_screen.dart';
import 'package:homebite/screens/verify_email_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:homebite/widgets/custom_button.dart';
import 'package:homebite/widgets/custom_text_field.dart';

// One login page for customer, business owner, and admin.
class LoginScreen extends StatefulWidget {
  final String statusMessage;

  const LoginScreen({super.key, this.statusMessage = ''});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthService auth = AuthService();
  String errorText = '';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    errorText = widget.statusMessage;
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _openAndClear(Widget page) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => page),
      (route) => false,
    );
  }

  Future<void> _login() async {
    String? error = auth.validateLogin(
      emailController.text,
      passwordController.text,
    );
    if (error != null) {
      setState(() {
        errorText = error;
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorText = '';
    });

    try {
      AppUser user = await auth.login(
        emailController.text,
        passwordController.text,
      );
      if (!mounted) return;

      String? statusMessage = AuthService.businessOwnerStatusMessage(
        user.role,
        user.status,
      );
      if (statusMessage != null) {
        await auth.logout();
        if (!mounted) return;
        setState(() {
          isLoading = false;
          errorText = statusMessage;
        });
        return;
      }

      if (user.role == 'business_owner' && !auth.isEmailVerified) {
        _openAndClear(const VerifyEmailScreen(forBusinessOwner: true));
        return;
      }

      if (user.role == 'customer' && !auth.isEmailVerified) {
        _openAndClear(const VerifyEmailScreen());
        return;
      }

      if (user.role != 'customer' &&
          user.role != 'business_owner' &&
          user.role != 'admin') {
        await auth.logout();
        if (!mounted) return;
        setState(() {
          isLoading = false;
          errorText = 'This account cannot sign in.';
        });
        return;
      }

      _openAndClear(HomeScreen(role: user.role));
    } catch (error) {
      if (!mounted) return;
      if (error.toString().contains('Account data was not found')) {
        await auth.logout();
        if (!mounted) return;
      }
      setState(() {
        isLoading = false;
        errorText = AuthService.friendlyError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          const Positioned(top: -90, left: -90, child: SoftCircle(size: 210)),
          const Positioned(
            bottom: -70,
            right: -80,
            child: SoftCircle(size: 210),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(32, 20, 32, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleBackButton(),
                  const SizedBox(height: 12),
                  const Center(child: AppLogo(height: 165)),
                  const SizedBox(height: 26),
                  const Center(
                    child: Text(
                      'Welcome back',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w400,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  CustomTextField(
                    label: 'Email address',
                    hint: 'Enter your email',
                    icon: Icons.mail_outline,
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 18),
                  CustomTextField(
                    label: 'Password',
                    hint: 'Enter your password',
                    icon: Icons.lock_outline,
                    controller: passwordController,
                    isPassword: true,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Forgot password?',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  if (errorText.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Center(
                        child: Text(
                          errorText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ),
                    ),
                  CustomButton(
                    text: 'Log in',
                    isLoading: isLoading,
                    onPressed: _login,
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'New to HomeBite? ',
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontStyle: FontStyle.italic,
                          fontSize: 13,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterTypeScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Sign up',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                            fontStyle: FontStyle.italic,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Continue as Guest',
                        style: TextStyle(
                          color: Color(0xFF6E6F96),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
