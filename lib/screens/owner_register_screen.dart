import 'package:flutter/material.dart';
import 'package:homebite/constants/app_colors.dart';
import 'package:homebite/screens/location_picker_screen.dart';
import 'package:homebite/screens/login_screen.dart';
import 'package:homebite/screens/verify_email_screen.dart';
import 'package:homebite/services/auth_service.dart';
import 'package:homebite/widgets/custom_button.dart';
import 'package:homebite/widgets/custom_text_field.dart';

// Two-step form that creates a business owner account.
class OwnerRegisterScreen extends StatefulWidget {
  const OwnerRegisterScreen({super.key});

  @override
  State<OwnerRegisterScreen> createState() => _OwnerRegisterScreenState();
}

class _OwnerRegisterScreenState extends State<OwnerRegisterScreen> {
  static const List<String> categories = [
    'Traditional',
    'Sweets',
    'Bakery',
    'Healthy',
  ];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController businessController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmController = TextEditingController();
  final TextEditingController permitController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController instagramController = TextEditingController();
  final TextEditingController facebookController = TextEditingController();
  final TextEditingController youtubeController = TextEditingController();
  final TextEditingController tiktokController = TextEditingController();
  final AuthService auth = AuthService();
  String? category;
  double? latitude;
  double? longitude;
  bool showBusinessStep = false;
  bool showInstagram = false;
  bool showFacebook = false;
  bool showYoutube = false;
  bool showTiktok = false;
  String nameError = '';
  String businessError = '';
  String emailError = '';
  String phoneError = '';
  String passwordError = '';
  String confirmError = '';
  String permitError = '';
  String descriptionError = '';
  String locationError = '';
  String categoryError = '';
  String instagramError = '';
  String facebookError = '';
  String youtubeError = '';
  String tiktokError = '';
  String formError = '';
  bool checkedAccount = false;
  bool checkedBusiness = false;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController.addListener(_onNameChanged);
    businessController.addListener(_onBusinessChanged);
    emailController.addListener(_onEmailChanged);
    phoneController.addListener(_onPhoneChanged);
    passwordController.addListener(_onPasswordChanged);
    confirmController.addListener(_onConfirmChanged);
    permitController.addListener(_onPermitChanged);
    descriptionController.addListener(_onDescriptionChanged);
    instagramController.addListener(_onInstagramChanged);
    facebookController.addListener(_onFacebookChanged);
    youtubeController.addListener(_onYoutubeChanged);
    tiktokController.addListener(_onTiktokChanged);
  }

  @override
  void dispose() {
    nameController.removeListener(_onNameChanged);
    businessController.removeListener(_onBusinessChanged);
    emailController.removeListener(_onEmailChanged);
    phoneController.removeListener(_onPhoneChanged);
    passwordController.removeListener(_onPasswordChanged);
    confirmController.removeListener(_onConfirmChanged);
    permitController.removeListener(_onPermitChanged);
    descriptionController.removeListener(_onDescriptionChanged);
    instagramController.removeListener(_onInstagramChanged);
    facebookController.removeListener(_onFacebookChanged);
    youtubeController.removeListener(_onYoutubeChanged);
    tiktokController.removeListener(_onTiktokChanged);
    nameController.dispose();
    businessController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    permitController.dispose();
    descriptionController.dispose();
    instagramController.dispose();
    facebookController.dispose();
    youtubeController.dispose();
    tiktokController.dispose();
    super.dispose();
  }

  void _onNameChanged() {
    if (!checkedAccount) return;
    setState(() {
      nameError = auth.fullNameError(nameController.text);
    });
  }

  void _onBusinessChanged() {
    if (!checkedBusiness) return;
    setState(() {
      businessError = auth.businessNameError(businessController.text);
    });
  }

  void _onEmailChanged() {
    if (!checkedAccount) return;
    setState(() {
      emailError = auth.emailError(emailController.text);
    });
  }

  void _onPhoneChanged() {
    if (!checkedAccount) return;
    setState(() {
      phoneError = auth.phoneError(phoneController.text);
    });
  }

  void _onPasswordChanged() {
    if (!checkedAccount) return;
    setState(() {
      passwordError = auth.passwordError(passwordController.text);
      confirmError = auth.confirmPasswordError(
        passwordController.text,
        confirmController.text,
      );
    });
  }

  void _onConfirmChanged() {
    if (!checkedAccount) return;
    setState(() {
      confirmError = auth.confirmPasswordError(
        passwordController.text,
        confirmController.text,
      );
    });
  }

  void _onPermitChanged() {
    if (!checkedBusiness) return;
    setState(() {
      permitError = auth.permitError(permitController.text);
    });
  }

  void _onDescriptionChanged() {
    if (!checkedBusiness) return;
    setState(() {
      descriptionError = auth.descriptionError(descriptionController.text);
    });
  }

  void _onInstagramChanged() => _refreshSocial('Instagram');
  void _onFacebookChanged() => _refreshSocial('Facebook');
  void _onYoutubeChanged() => _refreshSocial('YouTube');
  void _onTiktokChanged() => _refreshSocial('TikTok');

  void _refreshSocial(String network) {
    if (!checkedBusiness) return;
    setState(() {
      if (network == 'Instagram') {
        instagramError = auth.socialLinkError(network, instagramController.text);
      } else if (network == 'Facebook') {
        facebookError = auth.socialLinkError(network, facebookController.text);
      } else if (network == 'YouTube') {
        youtubeError = auth.socialLinkError(network, youtubeController.text);
      } else {
        tiktokError = auth.socialLinkError(network, tiktokController.text);
      }
    });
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
      if (checkedBusiness) {
        locationError = auth.businessLocationError(latitude, longitude);
      }
    });
  }

  bool _readAccountErrors() {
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

  bool _readBusinessErrors() {
    businessError = auth.businessNameError(businessController.text);
    permitError = auth.permitError(permitController.text);
    descriptionError = auth.descriptionError(descriptionController.text);
    locationError = auth.businessLocationError(latitude, longitude);
    categoryError = auth.categoryError(category);
    instagramError = auth.socialLinkError('Instagram', instagramController.text);
    facebookError = auth.socialLinkError('Facebook', facebookController.text);
    youtubeError = auth.socialLinkError('YouTube', youtubeController.text);
    tiktokError = auth.socialLinkError('TikTok', tiktokController.text);
    if (instagramError.isNotEmpty) showInstagram = true;
    if (facebookError.isNotEmpty) showFacebook = true;
    if (youtubeError.isNotEmpty) showYoutube = true;
    if (tiktokError.isNotEmpty) showTiktok = true;
    return businessError.isEmpty &&
        permitError.isEmpty &&
        descriptionError.isEmpty &&
        locationError.isEmpty &&
        categoryError.isEmpty &&
        instagramError.isEmpty &&
        facebookError.isEmpty &&
        youtubeError.isEmpty &&
        tiktokError.isEmpty;
  }

  void _goToBusinessStep() {
    bool valid = _readAccountErrors();
    setState(() {
      checkedAccount = true;
      formError = '';
      if (valid) {
        showBusinessStep = true;
      }
    });
  }

  void _back() {
    if (showBusinessStep) {
      setState(() {
        showBusinessStep = false;
        formError = '';
      });
      return;
    }
    Navigator.pop(context);
  }

  Future<void> _createAccount() async {
    bool valid = _readBusinessErrors();
    setState(() {
      checkedBusiness = true;
      formError = '';
    });
    if (!valid) return;

    setState(() {
      isLoading = true;
    });

    try {
      bool emailSent = await auth.registerOwner(
        fullName: nameController.text,
        businessName: businessController.text,
        email: emailController.text,
        phone: phoneController.text,
        password: passwordController.text,
        permitNumber: permitController.text,
        description: descriptionController.text,
        latitude: latitude!,
        longitude: longitude!,
        category: category!,
        instagram: instagramController.text,
        facebook: facebookController.text,
        youtube: youtubeController.text,
        tiktok: tiktokController.text,
      );
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => VerifyEmailScreen(
            forBusinessOwner: true,
            sendOnOpen: !emailSent,
          ),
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
          checkedAccount = true;
          showBusinessStep = false;
        } else {
          formError = AuthService.friendlyError(error);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !showBusinessStep,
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
                Stack(
                  children: [
                    CircleBackButton(onPressed: _back),
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Center(child: AppLogo(height: 118)),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Center(
                  child: Text(
                    'Business Owner\nRegistration',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w400,
                      color: AppColors.darkGreen,
                      height: 1.3,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: showBusinessStep ? _businessStep() : _accountStep(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _socialIcon({
    required IconData icon,
    required String label,
    required bool open,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: open ? AppColors.decoration : AppColors.fieldFill,
              shape: BoxShape.circle,
              border: Border.all(
                color: open ? AppColors.primary : AppColors.fieldBorder,
              ),
            ),
            child: Icon(
              icon,
              color: open ? AppColors.darkGreen : AppColors.iconGrey,
              size: 22,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: AppColors.darkGreen,
        ),
      ),
    );
  }

  Widget _errorMessage() {
    if (formError.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Center(
        child: Text(
          formError,
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.error),
        ),
      ),
    );
  }

  Widget _accountStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Account Information'),
        CustomTextField(
          label: 'Full Name',
          hint: 'Enter your full name',
          icon: Icons.person_outline,
          controller: nameController,
          errorText: nameError,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          label: 'Email Address',
          hint: 'Enter your email',
          icon: Icons.mail_outline,
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          errorText: emailError,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          label: 'Phone Number',
          hint: 'Enter your phone number',
          icon: Icons.phone_outlined,
          controller: phoneController,
          keyboardType: TextInputType.number,
          errorText: phoneError,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          label: 'Password',
          hint: 'Enter your password',
          icon: Icons.lock_outline,
          controller: passwordController,
          isPassword: true,
          errorText: passwordError,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          label: 'Confirm Password',
          hint: 'Re-enter your password',
          icon: Icons.lock_outline,
          controller: confirmController,
          isPassword: true,
          errorText: confirmError,
        ),
        const SizedBox(height: 24),
        _errorMessage(),
        CustomButton(
          text: 'Go to Business Information',
          onPressed: _goToBusinessStep,
        ),
      ],
    );
  }

  Widget _businessStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Business Information'),
        CustomTextField(
          label: 'Commercial Registration Number',
          hint: 'Enter your 7-digit CR number',
          controller: permitController,
          keyboardType: TextInputType.number,
          errorText: permitError,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          label: 'Business Name',
          hint: 'Enter your business name',
          controller: businessController,
          errorText: businessError,
        ),
        const SizedBox(height: 12),
        CustomTextField(
          label: 'Business Description',
          hint: 'Tell us about your home-based food business',
          controller: descriptionController,
          maxLines: 4,
          errorText: descriptionError,
        ),
        const SizedBox(height: 12),
        const FieldLabel('Business Location'),
        LocationButton(
          selected: latitude != null && longitude != null,
          emptyText: 'Select Business Location',
          errorText: locationError,
          onTap: _pickLocation,
        ),
        const SizedBox(height: 12),
        const FieldLabel('Business Category'),
        DropdownButtonFormField<String>(
          initialValue: category,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.iconGrey,
          ),
          dropdownColor: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          style: const TextStyle(
            color: AppColors.textDark,
            fontStyle: FontStyle.italic,
            fontSize: 15,
          ),
          decoration: fieldDecoration(
            hint: 'Select your business category',
            hasError: categoryError.isNotEmpty,
          ),
          items: categories
              .map(
                (item) => DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              category = value;
              if (checkedBusiness) {
                categoryError = auth.categoryError(value);
              }
            });
          },
        ),
        if (categoryError.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              categoryError,
              style: const TextStyle(color: AppColors.error, fontSize: 12),
            ),
          ),
        const SizedBox(height: 22),
        _sectionTitle('Social Media (Optional)'),
        const Text(
          'Add a profile link, or leave these blank.',
          style: TextStyle(color: AppColors.textGrey, fontSize: 13),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _socialIcon(
              icon: Icons.camera_alt_outlined,
              label: 'Instagram',
              open: showInstagram,
              onTap: () => setState(() => showInstagram = !showInstagram),
            ),
            _socialIcon(
              icon: Icons.facebook,
              label: 'Facebook',
              open: showFacebook,
              onTap: () => setState(() => showFacebook = !showFacebook),
            ),
            _socialIcon(
              icon: Icons.smart_display_outlined,
              label: 'YouTube',
              open: showYoutube,
              onTap: () => setState(() => showYoutube = !showYoutube),
            ),
            _socialIcon(
              icon: Icons.music_note_outlined,
              label: 'TikTok',
              open: showTiktok,
              onTap: () => setState(() => showTiktok = !showTiktok),
            ),
          ],
        ),
        if (showInstagram) ...[
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Instagram',
            hint: 'https://instagram.com/yourbusiness',
            controller: instagramController,
            keyboardType: TextInputType.url,
            errorText: instagramError,
          ),
        ],
        if (showFacebook) ...[
          const SizedBox(height: 12),
          CustomTextField(
            label: 'Facebook',
            hint: 'https://facebook.com/yourbusiness',
            controller: facebookController,
            keyboardType: TextInputType.url,
            errorText: facebookError,
          ),
        ],
        if (showYoutube) ...[
          const SizedBox(height: 12),
          CustomTextField(
            label: 'YouTube',
            hint: 'https://youtube.com/@yourbusiness',
            controller: youtubeController,
            keyboardType: TextInputType.url,
            errorText: youtubeError,
          ),
        ],
        if (showTiktok) ...[
          const SizedBox(height: 12),
          CustomTextField(
            label: 'TikTok',
            hint: 'https://tiktok.com/@yourbusiness',
            controller: tiktokController,
            keyboardType: TextInputType.url,
            errorText: tiktokError,
          ),
        ],
        const SizedBox(height: 24),
        _errorMessage(),
        CustomButton(
          text: 'Create Business Account',
          isLoading: isLoading,
          onPressed: _createAccount,
        ),
        const SizedBox(height: 20),
        Row(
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
        ),
      ],
    );
  }
}
