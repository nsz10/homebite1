import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/location_picker_screen.dart';
import 'package:homebite/screens/login_screen.dart';
import 'package:homebite/screens/verify_email_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:homebite/widgets/custom_button.dart';
import 'package:homebite/widgets/custom_text_field.dart';

// Form that creates a customer account.
class CustomerRegisterScreen extends StatefulWidget {
  const CustomerRegisterScreen({super.key});

  @override
  State<CustomerRegisterScreen> createState() => _CustomerRegisterScreenState();
}

class _CustomerRegisterScreenState extends State<CustomerRegisterScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  final AuthService auth = AuthService();
  String nameError = '';
  String emailError = '';
  String phoneError = '';
  String passwordError = '';
  String confirmError = '';
  String formError = '';
  double? latitude;
  double? longitude;
  bool checked = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController.addListener(_onNameChanged);
    emailController.addListener(_onEmailChanged);
    phoneController.addListener(_onPhoneChanged);
    passwordController.addListener(_onPasswordChanged);
    confirmController.addListener(_onConfirmChanged);
  }

  @override
  void dispose() {
    nameController.removeListener(_onNameChanged);
    emailController.removeListener(_onEmailChanged);
    phoneController.removeListener(_onPhoneChanged);
    passwordController.removeListener(_onPasswordChanged);
    confirmController.removeListener(_onConfirmChanged);
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    if (!checked) return;
    setState(() {
      nameError = auth.fullNameError(nameController.text);
    });
  }

  void _onEmailChanged() {
    if (!checked) return;
    setState(() {
      emailError = auth.emailError(emailController.text);
    });
  }

  void _onPhoneChanged() {
    if (!checked) return;
    setState(() {
      phoneError = auth.phoneError(phoneController.text);
    });
  }

  void _onPasswordChanged() {
    if (!checked) return;
    setState(() {
      passwordError = auth.passwordError(passwordController.text);
      confirmError = auth.confirmPasswordError(
        passwordController.text,
        confirmController.text,
      );
    });
  }

  void _onConfirmChanged() {
    if (!checked) return;
    setState(() {
      confirmError = auth.confirmPasswordError(
        passwordController.text,
        confirmController.text,
      );
    });
  }

  bool _readFieldErrors() {
    nameError = auth.fullNameError(nameController.text);
    emailError = auth.emailError(emailController.text);
    phoneError = auth.phoneError(phoneController.text);
    passwordError = auth.passwordError(passwordController.text);
    confirmError = auth.confirmPasswordError(
      passwordController.text,
      confirmController.text,
    );
    return nameError.isEmpty &&
        emailError.isEmpty &&
        phoneError.isEmpty &&
        passwordError.isEmpty &&
        confirmError.isEmpty;
  }

  Future<void> _pickLocation() async {
    PickedLocation? picked = await Navigator.push<PickedLocation>(
      context,
      MaterialPageRoute(
        builder: (context) => LocationPickerScreen(
          latitude: latitude,
          longitude: longitude,
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      latitude = picked.latitude;
      longitude = picked.longitude;
    });
  }

  Future<void> _createAccount() async {
    bool valid = _readFieldErrors();
    setState(() {
      checked = true;
      formError = '';
    });
    if (!valid) return;

    setState(() {
      isLoading = true;
    });

    try {
      bool emailSent = await auth.registerCustomer(
        fullName: nameController.text,
        email: emailController.text,
        phone: phoneController.text,
        password: passwordController.text,
        latitude: latitude,
        longitude: longitude,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => VerifyEmailScreen(sendOnOpen: !emailSent),
        ),
        (route) => false,
      );
    } catch (error) {
      if (!mounted) return;
      String? taken = AuthService.emailTakenMessage(error);
      setState(() {
        isLoading = false;
        if (taken != null) {
          emailError = taken;
          formError = '';
        } else {
          formError = AuthService.friendlyError(error);
        }
      });
    }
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
              const Stack(
                children: [
                  CircleBackButton(),
                  Padding(
                    padding: EdgeInsets.only(top: 20),
                    child: Center(child: AppLogo(height: 118)),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const Center(
                child: Text(
                  'Customer Registration',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w400,
                    color: AppColors.darkGreen,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CustomTextField(
                label: 'Full Name',
                hint: 'Enter your full name',
                icon: Icons.person_outline,
                controller: nameController,
                errorText: nameError,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Email',
                hint: 'Enter your email',
                icon: Icons.mail_outline,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                errorText: emailError,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Phone Number',
                hint: 'Enter your phone number',
                icon: Icons.phone_outlined,
                controller: phoneController,
                keyboardType: TextInputType.number,
                errorText: phoneError,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Password',
                hint: 'Enter your password',
                icon: Icons.lock_outline,
                controller: passwordController,
                isPassword: true,
                errorText: passwordError,
              ),
              const SizedBox(height: 14),
              CustomTextField(
                label: 'Confirm Password',
                hint: 'Re-enter your password',
                icon: Icons.lock_outline,
                controller: confirmController,
                isPassword: true,
                errorText: confirmError,
              ),
              const SizedBox(height: 14),
              const FieldLabel('Location (Optional)'),
              LocationButton(
                selected: latitude != null && longitude != null,
                emptyText: 'Add your location (Optional)',
                onTap: _pickLocation,
              ),
              const SizedBox(height: 30),
              if (formError.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Center(
                    child: Text(
                      formError,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
                ),
              CustomButton(
                text: 'Create Account',
                isLoading: isLoading,
                onPressed: _createAccount,
              ),
              const SizedBox(height: 20),
              const _LoginLink(),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginLink extends StatelessWidget {
  const _LoginLink();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text(
          'Already have an account? ',
          style: TextStyle(
            color: AppColors.textGrey,
            fontStyle: FontStyle.italic,
            fontSize: 13,
          ),
        ),
        GestureDetector(
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
          child: const Text(
            'Login',
            style: TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}
