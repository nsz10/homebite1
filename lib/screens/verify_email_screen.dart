import 'dart:async';

import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/account_created_screen.dart';
import 'package:homebite/screens/welcome_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:homebite/widgets/custom_button.dart';

// Shown after registration until the user clicks the link in their email.
class VerifyEmailScreen extends StatefulWidget {
  final bool forBusinessOwner;
  final bool sendOnOpen;

  const VerifyEmailScreen({
    super.key,
    this.forBusinessOwner = false,
    this.sendOnOpen = false,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const int resendSeconds = 45;

  final AuthService auth = AuthService();
  Timer? timer;
  int secondsLeft = resendSeconds;
  bool isChecking = false;
  bool isSending = false;
  String messageText = '';
  bool messageIsError = false;

  @override
  void initState() {
    super.initState();
    if (widget.sendOnOpen) {
      secondsLeft = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _sendAgain(fromOpen: true);
      });
    } else {
      _startTimer();
    }
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    timer?.cancel();
    secondsLeft = resendSeconds;
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft <= 1) {
        t.cancel();
      }
      setState(() {
        secondsLeft--;
      });
    });
  }

  Future<void> _continue() async {
    setState(() {
      isChecking = true;
      messageText = '';
    });
    try {
      bool verified = await auth.checkEmailVerified();
      if (!mounted) return;
      if (verified) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (context) => AccountCreatedScreen(
              forBusinessOwner: widget.forBusinessOwner,
            ),
          ),
          (route) => false,
        );
        return;
      }
      setState(() {
        isChecking = false;
        messageIsError = true;
        messageText =
            'Your email is not verified yet. Please tap the link in your email.';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isChecking = false;
        messageIsError = true;
        messageText = AuthService.friendlyError(error);
      });
    }
  }

  Future<void> _sendAgain({bool fromOpen = false}) async {
    if (!fromOpen && secondsLeft > 0) {
      setState(() {
        messageIsError = true;
        messageText = 'Please wait before sending the link again.';
      });
      return;
    }
    setState(() {
      isSending = true;
      messageText = '';
    });
    try {
      await auth.sendVerificationEmail();
      if (!mounted) return;
      setState(() {
        isSending = false;
        messageIsError = false;
        messageText = 'A new verification link was sent.';
      });
      _startTimer();
    } catch (error) {
      if (!mounted) return;
      setState(() {
        isSending = false;
        messageIsError = true;
        messageText = AuthService.friendlyError(error);
      });
    }
  }

  Future<void> _back() async {
    await auth.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const WelcomeScreen()),
      (route) => false,
    );
  }

  String get _countdown {
    int seconds = secondsLeft < 0 ? 0 : secondsLeft;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    String email = auth.currentEmail;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _back();
      },
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 20, 32, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleBackButton(onPressed: _back),
                const SizedBox(height: 22),
                const Center(
                  child: Text(
                    'Verify email',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(height: 86),
                Center(
                  child: Container(
                    width: 160,
                    height: 160,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.infoBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Text('✉️', style: TextStyle(fontSize: 56)),
                  ),
                ),
                const SizedBox(height: 30),
                const Center(
                  child: Text(
                    'Check your inbox',
                    style: TextStyle(
                      color: AppColors.textDark,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'We sent a verification link to\n$email. Tap the link to activate your account.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textGrey,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 36),
                SolidButton(
                  text: 'I have verified – continue',
                  isLoading: isChecking,
                  onPressed: _continue,
                ),
                const SizedBox(height: 10),
                SolidButton(
                  text: "I Didn't get it - Send again",
                  outlined: true,
                  color: AppColors.resetGreen,
                  isLoading: isSending,
                  onPressed: _sendAgain,
                ),
                const SizedBox(height: 22),
                if (secondsLeft > 0)
                  Center(
                    child: Text(
                      'Resend link in $_countdown',
                      style: const TextStyle(
                        color: AppColors.textGrey,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                if (messageText.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Center(
                      child: Text(
                        messageText,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: messageIsError
                              ? AppColors.error
                              : AppColors.resetSuccessText,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
