import 'dart:math';

import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/login_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:homebite/widgets/custom_button.dart';

// Shown after the verification link is confirmed.
class AccountCreatedScreen extends StatelessWidget {
  final bool forBusinessOwner;

  const AccountCreatedScreen({super.key, this.forBusinessOwner = false});

  Future<void> _backToLogin(BuildContext context) async {
    await AuthService().logout();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
          child: Column(
            children: [
              const Spacer(flex: 2),
              const SizedBox(
                width: 168,
                height: 168,
                child: CustomPaint(painter: _SuccessRingPainter()),
              ),
              const SizedBox(height: 36),
              const Text(
                'Account Created Successfully! 🎉',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const SizedBox(height: 22),
              _messageCard(forBusinessOwner),
              const Spacer(flex: 3),
              CustomButton(
                text: 'Back to Login',
                onPressed: () => _backToLogin(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _messageCard(bool forBusinessOwner) {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
    decoration: BoxDecoration(
      color: AppColors.infoBg,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 18,
          height: 18,
          margin: const EdgeInsets.only(top: 2),
          decoration: const BoxDecoration(
            color: Color(0xFF5B8FA8),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Text(
            'i',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: forBusinessOwner ? _ownerMessage() : _customerMessage(),
        ),
      ],
    ),
  );
}

Widget _ownerMessage() {
  return const Text.rich(
    TextSpan(
      style: TextStyle(
        color: AppColors.textDark,
        fontSize: 14.5,
        height: 1.45,
      ),
      children: [
        TextSpan(
          text: 'Your business account has been created successfully and is ',
        ),
        TextSpan(
          text: 'now pending admin approval',
          style: TextStyle(
            color: AppColors.error,
            fontWeight: FontWeight.w700,
          ),
        ),
        TextSpan(
          text:
              '. You will be notified once your account is approved.',
        ),
      ],
    ),
    textAlign: TextAlign.center,
  );
}

Widget _customerMessage() {
  return const Text(
    'Your account has been created successfully. You can now log in and start using HomeBite.',
    textAlign: TextAlign.center,
    style: TextStyle(
      color: AppColors.textDark,
      fontSize: 14.5,
      height: 1.45,
    ),
  );
}

// Grey ring of rounded bars, darker near the top like the design.
class _SuccessRingPainter extends CustomPainter {
  const _SuccessRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    const int bars = 16;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius = size.width * 0.34;
    const double barWidth = 11;
    const double barHeight = 26;

    for (int i = 0; i < bars; i++) {
      double angle = -pi / 2 + (i * 2 * pi / bars);
      double fade = (cos(angle - (-pi / 2 + 0.35)) + 1) / 2;
      Color color = Color.lerp(
        const Color(0xFFD5D5D5),
        const Color(0xFF1C1C1C),
        fade,
      )!;
      Paint paint = Paint()..color = color;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angle + pi / 2);
      canvas.translate(0, -radius);
      RRect bar = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: barWidth,
          height: barHeight,
        ),
        const Radius.circular(6),
      );
      canvas.drawRRect(bar, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
