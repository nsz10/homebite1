import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/login_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:homebite/widgets/custom_button.dart';

// Sends a Firebase password reset email.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController emailController = TextEditingController();
  final AuthService auth = AuthService();
  String errorText = '';
  bool linkSent = false;
  bool checked = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    emailController.addListener(_onEmailChanged);
  }

  @override
  void dispose() {
    emailController.removeListener(_onEmailChanged);
    emailController.dispose();
    super.dispose();
  }

  String _emailMessage() {
    if (auth.emailError(emailController.text).isNotEmpty) {
      return 'Please enter a valid email address.';
    }
    return '';
  }

  void _onEmailChanged() {
    if (linkSent) {
      setState(() {
        linkSent = false;
      });
    }
    if (!checked || errorText.isEmpty) return;
    String error = _emailMessage();
    if (error.isEmpty || error != errorText) {
      setState(() {
        errorText = error;
      });
    }
  }

  Future<void> _sendLink() async {
    String error = _emailMessage();
    if (error.isNotEmpty) {
      setState(() {
        checked = true;
        errorText = error;
        linkSent = false;
      });
      return;
    }

    setState(() {
      checked = true;
      isLoading = true;
      errorText = '';
      linkSent = false;
    });

    try {
      await auth.sendResetEmail(emailController.text);
      if (!mounted) return;
      setState(() {
        isLoading = false;
        linkSent = true;
      });
    } catch (error) {
      debugPrint('Forgot password failed: $error');
      if (!mounted) return;
      setState(() {
        isLoading = false;
        linkSent = false;
        errorText = _resetError(error);
      });
    }
  }

  String _resetError(Object error) {
    if (error is EmailNotRegisteredException) {
      return 'Account data was not found.';
    }
    if (error is FirebaseAuthException && error.code == 'user-not-found') {
      return 'Account data was not found.';
    }
    if (error is FirebaseAuthException && error.code == 'invalid-email') {
      return 'Please enter a valid email address.';
    }
    return 'Something went wrong. Please try again.';
  }

  void _backToLogin() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.softBackground,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(30, 20, 30, 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 44,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      const Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: CircleBackButton(),
                          ),
                          Text(
                            'Forgot  password',
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 92),
                      _resetCard(),
                      const SizedBox(height: 76),
                      if (linkSent) _successBox(),
                      const Spacer(),
                      const SizedBox(height: 32),
                      CustomButton(
                        text: 'Back to Login',
                        onPressed: _backToLogin,
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _resetCard() {
    bool hasError = errorText.isNotEmpty;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 7),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 26),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Forget Password ?',
            style: TextStyle(
              color: AppColors.orange,
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            "Enter your email and we'll send a reset link.",
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 12.5,
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: AppColors.textDark, fontSize: 15),
            decoration: InputDecoration(
              hintText: 'Email address',
              hintStyle: const TextStyle(color: Color(0xFF9A9A9A)),
              filled: true,
              fillColor: AppColors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 14,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: hasError ? AppColors.error : AppColors.lightGreen,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: hasError ? AppColors.error : AppColors.primary,
                  width: 1.4,
                ),
              ),
            ),
          ),
          if (hasError)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                errorText,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ),
          const SizedBox(height: 16),
          SolidButton(
            text: 'Send Reset Link',
            color: AppColors.resetGreen,
            isLoading: isLoading,
            onPressed: _sendLink,
          ),
        ],
      ),
    );
  }

  Widget _successBox() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 11),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: AppColors.resetSuccessBg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check,
              size: 16,
              color: AppColors.resetSuccessText,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Password reset link has been sent to your email.',
              style: TextStyle(
                color: AppColors.resetSuccessText,
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
