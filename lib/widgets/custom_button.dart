import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';

// Green gradient button, or a white secondary button.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isSecondary;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isSecondary = false,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor = AppColors.darkGreen;
    Widget child;
    if (isLoading) {
      child = SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.4, color: textColor),
      );
    } else {
      child = Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor,
          fontSize: 18,
          fontWeight: FontWeight.w500,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 50,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isSecondary
              ? const LinearGradient(
                  colors: [AppColors.white, AppColors.secondaryEnd],
                )
              : const LinearGradient(
                  colors: [
                    AppColors.buttonStart,
                    AppColors.buttonMiddle,
                    AppColors.buttonEnd,
                  ],
                ),
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(25),
            ),
          ),
          onPressed: isLoading ? null : onPressed,
          child: child,
        ),
      ),
    );
  }
}

// Solid rounded button used on the Verify email and Forgot password pages.
class SolidButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color color;
  final bool outlined;

  const SolidButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.color = AppColors.solidGreen,
    this.outlined = false,
  });

  @override
  Widget build(BuildContext context) {
    Widget child;
    if (isLoading) {
      child = SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          color: outlined ? color : AppColors.white,
        ),
      );
    } else {
      child = Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: outlined ? AppColors.textGrey : AppColors.white,
          fontSize: outlined ? 13 : 15,
          fontWeight: outlined ? FontWeight.w400 : FontWeight.bold,
          fontStyle: FontStyle.italic,
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: outlined ? 47 : 48,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: outlined ? AppColors.white : color,
          disabledBackgroundColor: outlined
              ? AppColors.white
              : color.withValues(alpha: 0.7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: outlined
                ? BorderSide(color: color, width: 1.4)
                : BorderSide.none,
          ),
        ),
        onPressed: isLoading ? null : onPressed,
        child: child,
      ),
    );
  }
}

// Round white back button shown at the top of the auth pages.
class CircleBackButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const CircleBackButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: const CircleBorder(
        side: BorderSide(color: AppColors.fieldBorder),
      ),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed ?? () => Navigator.maybePop(context),
        child: const SizedBox(
          width: 40,
          height: 40,
          child: Icon(Icons.arrow_back, size: 20, color: AppColors.textDark),
        ),
      ),
    );
  }
}

// Light green circle used to decorate page corners.
class SoftCircle extends StatelessWidget {
  final double size;

  const SoftCircle({super.key, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: AppColors.decoration,
        shape: BoxShape.circle,
      ),
    );
  }
}

// HomeBite logo, with the tagline shown as its own text underneath.
class AppLogo extends StatelessWidget {
  final double height;

  const AppLogo({super.key, this.height = 140});

  static const Color _tagline = Color(0xFF9A8B61);
  static const Color _taglineLine = Color(0xFFAEA280);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/logo.png',
            height: height,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.restaurant_menu,
                size: height * 0.55,
                color: AppColors.primary,
              );
            },
          ),
          SizedBox(height: height * 0.045),
          Row(
            children: [
              Expanded(child: Container(height: 1, color: _taglineLine)),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  'HOMEMADE FOOD, MADE WITH LOVE',
                  style: TextStyle(
                    color: _tagline,
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(child: Container(height: 1, color: _taglineLine)),
            ],
          ),
        ],
      ),
    );
  }
}
