import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/customer_register_screen.dart';
import 'package:homebite/screens/owner_register_screen.dart';
import 'package:homebite/widgets/custom_button.dart';

// The user picks Customer or Business Owner before the form.
class RegisterTypeScreen extends StatefulWidget {
  const RegisterTypeScreen({super.key});

  @override
  State<RegisterTypeScreen> createState() => _RegisterTypeScreenState();
}

class _RegisterTypeScreenState extends State<RegisterTypeScreen> {
  String selectedType = '';
  String errorText = '';

  void _continue() {
    if (selectedType == '') {
      setState(() {
        errorText = 'Please choose an account type.';
      });
      return;
    }
    Widget page = const CustomerRegisterScreen();
    if (selectedType == 'owner') {
      page = const OwnerRegisterScreen();
    }
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 20, 32, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleBackButton(),
              const SizedBox(height: 10),
              const Center(child: AppLogo(height: 165)),
              const SizedBox(height: 30),
              const Center(
                child: Text(
                  'Create Your Account',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Center(
                child: Text(
                  'Choose your account type to continue.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textGrey,
                    fontStyle: FontStyle.italic,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(height: 26),
              _typeCard(
                type: 'customer',
                title: 'Customer',
                text:
                    'Discover home-based food businesses, view food products and prices, and interact with businesses.',
              ),
              const SizedBox(height: 18),
              _typeCard(
                type: 'owner',
                title: 'Business Owner',
                text:
                    'Create and manage your home-based food business profile and food products.',
              ),
              const SizedBox(height: 34),
              if (errorText.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Center(
                    child: Text(
                      errorText,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              CustomButton(text: 'Continue', onPressed: _continue),
            ],
          ),
        ),
      ),
    );
  }

  Widget _typeCard({
    required String type,
    required String title,
    required String text,
  }) {
    bool selected = selectedType == type;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () {
        setState(() {
          selectedType = type;
          errorText = '';
        });
      },
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 140),
        padding: const EdgeInsets.fromLTRB(20, 22, 18, 20),
        decoration: BoxDecoration(
          color: selected ? AppColors.softBackground : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.darkGreen : AppColors.cardBorder,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? AppColors.darkGreen : AppColors.cardBorder,
                  size: 24,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              text,
              style: const TextStyle(
                color: AppColors.textGrey,
                fontStyle: FontStyle.italic,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
