import 'dart:convert';
import 'dart:isolate';
import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Simple user data saved in the Firestore "users" collection.
class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final String status;
  final String businessName;
  final String permitNumber;

  const AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.status,
    required this.businessName,
    required this.permitNumber,
  });
}

// Thrown when Forgot Password is used with an email that has no Auth account.
class EmailNotRegisteredException implements Exception {}

// All Firebase Auth and Firestore calls are in this class.
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ---------------------------------------------------------------------------
  // Shared helpers
  // ---------------------------------------------------------------------------

  // Firebase treats emails as case-insensitive. Store and compare one form.
  String _normalizeEmail(String email) {
    return email.trim().toLowerCase();
  }

  bool _isEmail(String email) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email.trim());
  }

  bool _isDigitsOnly(String value) {
    return RegExp(r'^[0-9]+$').hasMatch(value.trim());
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  // Field messages for the registration forms. Empty means the field is valid.
  String fullNameError(String fullName) {
    if (fullName.trim().isEmpty) {
      return 'Please enter your full name.';
    }
    if (fullName.trim().length < 5) {
      return 'Full name must be at least 5 characters.';
    }
    return '';
  }

  String emailError(String email) {
    if (email.trim().isEmpty) {
      return 'Please enter your email.';
    }
    if (!_isEmail(email)) {
      return 'Please enter a valid email address.';
    }
    return '';
  }

  String phoneError(String phone) {
    String value = phone.trim();
    if (value.isEmpty) {
      return 'Please enter your phone number.';
    }
    if (!_isDigitsOnly(value)) {
      return 'Phone number must contain numbers only.';
    }
    if (value.length != 8) {
      return 'Phone number must be exactly 8 digits.';
    }
    if (!value.startsWith('7') && !value.startsWith('9')) {
      return 'Phone number must start with 7 or 9.';
    }
    return '';
  }

  String passwordError(String password) {
    if (password.isEmpty) {
      return 'Please enter your password.';
    }
    if (password.length < 7) {
      return 'Password must be at least 7 characters.';
    }
    bool hasLetter = RegExp(r'[A-Za-z]').hasMatch(password);
    bool hasNumber = RegExp(r'[0-9]').hasMatch(password);
    if (!hasLetter || !hasNumber) {
      return 'Password must contain letters and numbers.';
    }
    bool hasSpecial = RegExp(r'[^A-Za-z0-9]').hasMatch(password);
    if (!hasSpecial) {
      return 'Password must include at least one special character.';
    }
    return '';
  }

  String confirmPasswordError(String password, String confirmPassword) {
    if (confirmPassword.isEmpty) {
      return 'Please re-enter your password.';
    }
    if (password != confirmPassword) {
      return 'Passwords do not match.';
    }
    return '';
  }

  String businessNameError(String businessName) {
    if (businessName.trim().isEmpty) {
      return 'Please enter your business name.';
    }
    return '';
  }

  String permitError(String permitNumber) {
    String value = permitNumber.trim();
    if (value.isEmpty) {
      return 'Please enter your Commercial Registration Number.';
    }
    if (!_isDigitsOnly(value)) {
      return 'Commercial Registration Number must contain numbers only.';
    }
    if (value.length != 7) {
      return 'Commercial Registration Number must be exactly 7 digits.';
    }
    return '';
  }

  String descriptionError(String description) {
    if (description.trim().isEmpty) {
      return 'Please enter your business description.';
    }
    return '';
  }

  // Owner location is a pin chosen on the map, not a pasted link.
  String businessLocationError(double? latitude, double? longitude) {
    if (latitude == null || longitude == null) {
      return 'Please select your business location.';
    }
    return '';
  }

  // Empty is allowed. A filled-in social link must be a normal web address.
  String socialLinkError(String network, String link) {
    String value = link.trim();
    if (value.isEmpty) {
      return '';
    }
    Uri? uri = Uri.tryParse(value);
    bool valid = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.contains('.');
    if (!valid) {
      return 'Please enter a valid $network URL.';
    }
    return '';
  }

  String categoryError(String? category) {
    if (category == null || category.isEmpty) {
      return 'Please select your business category.';
    }
    return '';
  }

  // Login form check. Messages stay different from the registration field checks.
  String? validateLogin(String email, String password) {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Please fill in all fields.';
    }
    if (!_isEmail(email)) {
      return 'Please enter a valid email.';
    }
    if (password.length < 7) {
      return 'Password must be at least 7 characters.';
    }
    return null;
  }

  String? validateEmail(String email) {
    if (email.trim().isEmpty) {
      return 'Please fill in all fields.';
    }
    if (!_isEmail(email)) {
      return 'Please enter a valid email.';
    }
    return null;
  }

  // Returns the first field message, used only as a backup check.
  String? _checkAccount({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
    required bool nameIsBusiness,
  }) {
    String nameMessage = nameIsBusiness
        ? businessNameError(fullName)
        : fullNameError(fullName);
    if (nameMessage.isNotEmpty) return nameMessage;
    String emailMessage = emailError(email);
    if (emailMessage.isNotEmpty) return emailMessage;
    String phoneMessage = phoneError(phone);
    if (phoneMessage.isNotEmpty) return phoneMessage;
    String passwordMessage = passwordError(password);
    if (passwordMessage.isNotEmpty) return passwordMessage;
    String confirmMessage = confirmPasswordError(password, confirmPassword);
    if (confirmMessage.isNotEmpty) return confirmMessage;
    return null;
  }

  String? validateCustomer({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) {
    return _checkAccount(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
      nameIsBusiness: false,
    );
  }

  // Step 1 of the business owner form (Account Information).
  String? validateOwnerAccount({
    required String businessName,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) {
    return _checkAccount(
      fullName: businessName,
      email: email,
      phone: phone,
      password: password,
      confirmPassword: confirmPassword,
      nameIsBusiness: true,
    );
  }

  // Step 2 of the business owner form (Business Information).
  String? validateOwnerBusiness({
    required String permitNumber,
    required String description,
    required double? latitude,
    required double? longitude,
    required String? category,
  }) {
    String permitMessage = permitError(permitNumber);
    if (permitMessage.isNotEmpty) return permitMessage;
    String descriptionMessage = descriptionError(description);
    if (descriptionMessage.isNotEmpty) return descriptionMessage;
    String locationMessage = businessLocationError(latitude, longitude);
    if (locationMessage.isNotEmpty) return locationMessage;
    String categoryMessage = categoryError(category);
    if (categoryMessage.isNotEmpty) return categoryMessage;
    return null;
  }

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  Future<AppUser> login(String email, String password) async {
    UserCredential result = await _auth.signInWithEmailAndPassword(
      email: _normalizeEmail(email),
      password: password,
    );
    return _readUser(result.user!.uid);
  }

  // Business owners stay out until an admin sets status to "active".
  // Customers, admins, and guests are not checked here.
  static String? businessOwnerStatusMessage(String role, String status) {
    if (role != 'business_owner') {
      return null;
    }
    String value = status.trim().toLowerCase();
    if (value == 'active') {
      return null;
    }
    if (value == 'rejected') {
      return 'Your account has been rejected.';
    }
    if (value == 'disabled') {
      return 'Your account has been disabled.';
    }
    return 'Your account is waiting for Admin approval.';
  }

  // ---------------------------------------------------------------------------
  // Customer Registration
  // ---------------------------------------------------------------------------

  // Create a customer who can use the app right away.
  // Returns false when Firebase could not send the verification email.
  Future<bool> registerCustomer({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    double? latitude,
    double? longitude,
  }) async {
    String normalizedEmail = _normalizeEmail(email);
    User created = await _createAuthAccount(normalizedEmail, password);
    AppUser user = AppUser(
      id: created.uid,
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      role: 'customer',
      status: 'active',
      businessName: '',
      permitNumber: '',
    );
    Map<String, dynamic> extra = {};
    if (latitude != null && longitude != null) {
      extra['latitude'] = latitude;
      extra['longitude'] = longitude;
    }
    await _saveNewUser(
      created,
      user,
      false,
      password: password,
      extra: extra,
    );
    return _sendVerificationEmail(created);
  }

  // ---------------------------------------------------------------------------
  // Business Owner Registration
  // ---------------------------------------------------------------------------

  // Create a business owner. The account stays pending until an admin approves it.
  Future<bool> registerOwner({
    required String fullName,
    required String businessName,
    required String email,
    required String phone,
    required String password,
    required String permitNumber,
    required String description,
    required double latitude,
    required double longitude,
    required String category,
    required String instagram,
    required String facebook,
    required String youtube,
    required String tiktok,
  }) async {
    String normalizedEmail = _normalizeEmail(email);
    User created = await _createAuthAccount(normalizedEmail, password);
    bool emailSent = await _sendVerificationEmail(created);
    AppUser user = AppUser(
      id: created.uid,
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      role: 'business_owner',
      status: 'pending',
      businessName: businessName.trim(),
      permitNumber: permitNumber.trim(),
    );
    await _saveNewUser(
      created,
      user,
      true,
      password: password,
      extra: {
        'businessDescription': description.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'businessCategory': category,
        'instagram': instagram.trim(),
        'facebook': facebook.trim(),
        'youtube': youtube.trim(),
        'tiktok': tiktok.trim(),
      },
    );
    return emailSent;
  }

  // ---------------------------------------------------------------------------
  // Registration helpers
  // ---------------------------------------------------------------------------

  // Registration-only message when Firebase says the email is taken.
  static String? emailTakenMessage(Object error) {
    if (error is FirebaseAuthException && error.code == 'email-already-in-use') {
      return 'This email is already registered.';
    }
    return null;
  }

  Future<User> _createAuthAccount(String email, String password) async {
    UserCredential result = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    return result.user!;
  }

  // If Firestore save fails, delete the Auth account so the email is not stuck.
  Future<void> _saveNewUser(
    User created,
    AppUser user,
    bool isOwner, {
    required String password,
    Map<String, dynamic> extra = const {},
  }) async {
    try {
      await _saveUser(user, isOwner, password: password, extra: extra);
    } catch (error) {
      await created.delete();
      rethrow;
    }
  }

  Future<void> _saveUser(
    AppUser user,
    bool isOwner, {
    required String password,
    Map<String, dynamic> extra = const {},
  }) async {
    // One-way hash only. Firebase Authentication keeps the real password.
    String passwordEncrypted = await Isolate.run(() => _hashPassword(password));
    Map<String, dynamic> data = {
      'fullName': user.fullName,
      'email': user.email,
      'phone': user.phone,
      'role': user.role,
      'status': user.status,
      'passwordEncrypted': passwordEncrypted,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (isOwner) {
      data['businessName'] = user.businessName;
      data['permitNumber'] = user.permitNumber;
    }
    data.addAll(extra);
    await _db.collection('users').doc(user.id).set(data);
  }

  // ---------------------------------------------------------------------------
  // Email Verification
  // ---------------------------------------------------------------------------

  String get currentEmail => _auth.currentUser?.email ?? '';

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  Future<void> sendVerificationEmail() async {
    User? current = _auth.currentUser;
    if (current == null) {
      throw Exception('Please log in again.');
    }
    await _sendEmailVerification(current);
  }

  // Reloads the Firebase user so a link clicked in the email is picked up.
  Future<bool> checkEmailVerified() async {
    User? current = _auth.currentUser;
    if (current == null) {
      return false;
    }
    await current.reload();
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> _sendEmailVerification(User user) async {
    await _auth.setLanguageCode('en');
    await user.sendEmailVerification();
  }

  // Sends the Firebase verification email to the address on this account.
  // Returns false when Firebase rejects the send, so the verify screen can try again.
  Future<bool> _sendVerificationEmail(User user) async {
    try {
      await _sendEmailVerification(user);
      return true;
    } catch (error) {
      try {
        await user.reload();
        User? current = _auth.currentUser;
        if (current == null) {
          return false;
        }
        await _sendEmailVerification(current);
        return true;
      } catch (error) {
        return false;
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Password Reset / Forgot Password
  // ---------------------------------------------------------------------------

  // Password reset hides missing emails when enumeration protection is on.
  // Sign-up still returns email-already-in-use, so Auth can answer this
  // without reading the Firestore users collection.
  Future<bool> _authAccountExists(String email) async {
    String probePassword = 'Hb${Random.secure().nextInt(1 << 32)}aA1!';
    try {
      UserCredential created = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: probePassword,
      );
      try {
        await created.user?.delete();
      } finally {
        if (_auth.currentUser != null) {
          await _auth.signOut();
        }
      }
      return false;
    } on FirebaseAuthException catch (error) {
      if (error.code == 'email-already-in-use') {
        return true;
      }
      rethrow;
    }
  }

  Future<void> sendResetEmail(String email) async {
    String normalizedEmail = _normalizeEmail(email);
    bool registered = await _authAccountExists(normalizedEmail);
    if (!registered) {
      throw EmailNotRegisteredException();
    }
    await _auth.setLanguageCode('en');
    await _auth.sendPasswordResetEmail(email: normalizedEmail);
  }

  // ---------------------------------------------------------------------------
  // Logout
  // ---------------------------------------------------------------------------

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ---------------------------------------------------------------------------
  // Other authentication-related functions
  // ---------------------------------------------------------------------------

  // Used when the app opens, so a logged-in user skips the welcome page.
  Future<AppUser?> getLoggedInUser() async {
    User? current = _auth.currentUser;
    if (current == null) {
      return null;
    }
    Map<String, dynamic>? data = await _loadUserData(current.uid);
    if (data == null) {
      await _auth.signOut();
      return null;
    }
    return _userFromMap(current.uid, data);
  }

  // Turn a Firebase error into a short message for the screen.
  static String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      String code = error.code;
      if (code == 'invalid-email') {
        return 'Please enter a valid email.';
      }
      if (code == 'wrong-password' ||
          code == 'user-not-found' ||
          code == 'invalid-credential') {
        return 'Wrong email or password.';
      }
      if (code == 'email-already-in-use') {
        return 'This email is already used.';
      }
      if (code == 'weak-password') {
        return 'Password is too weak.';
      }
      if (code == 'network-request-failed') {
        return 'No internet connection. Please try again.';
      }
      if (code == 'too-many-requests') {
        return 'Too many tries. Please wait and try again.';
      }
      if (code == 'operation-not-allowed' ||
          code == 'configuration-not-found') {
        return 'Email/Password sign-in is not enabled in Firebase.';
      }
      if (code == 'user-disabled') {
        return 'This account has been disabled.';
      }
    }
    if (error is FirebaseException &&
        (error.code == 'unavailable' || error.code == 'network-request-failed')) {
      return 'No internet connection. Please try again.';
    }
    if (error is FirebaseException && error.code == 'permission-denied') {
      return 'Firestore rules blocked this request.';
    }
    if (error is FirebaseException && error.code == 'not-found') {
      return 'Firestore database was not found.';
    }
    String text = error.toString();
    if (text.contains('network') || text.contains('SocketException')) {
      return 'No internet connection. Please try again.';
    }
    if (text.contains('Account data was not found')) {
      return 'Account data was not found.';
    }
    return 'Something went wrong. Please try again.';
  }

  AppUser _userFromMap(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      fullName: (data['fullName'] ?? '').toString(),
      email: (data['email'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      role: (data['role'] ?? '').toString(),
      status: (data['status'] ?? '').toString(),
      businessName: (data['businessName'] ?? '').toString(),
      permitNumber: (data['permitNumber'] ?? '').toString(),
    );
  }

  Future<Map<String, dynamic>?> _loadUserData(String uid) async {
    DocumentSnapshot<Map<String, dynamic>> doc =
        await _db.collection('users').doc(uid).get();
    Map<String, dynamic>? data = doc.data();
    if (!doc.exists || data == null) {
      return null;
    }
    return data;
  }

  Future<AppUser> _readUser(String uid) async {
    Map<String, dynamic>? data = await _loadUserData(uid);
    if (data == null) {
      throw Exception('Account data was not found.');
    }
    return _userFromMap(uid, data);
  }
}

// Salted PBKDF2-HMAC-SHA256. The result cannot be turned back into the password.
String _hashPassword(String password) {
  const int iterations = 100000;
  Random random = Random.secure();
  List<int> salt = List<int>.generate(16, (_) => random.nextInt(256));
  List<int> hash = _pbkdf2(
    utf8.encode(password),
    salt,
    iterations,
    32,
  );
  return 'pbkdf2_sha256\$$iterations\$${base64Encode(salt)}\$${base64Encode(hash)}';
}

List<int> _pbkdf2(
  List<int> password,
  List<int> salt,
  int iterations,
  int length,
) {
  Hmac hmac = Hmac(sha256, password);
  int blocks = (length / 32).ceil();
  List<int> result = [];
  for (int block = 1; block <= blocks; block++) {
    List<int> blockIndex = [
      (block >> 24) & 255,
      (block >> 16) & 255,
      (block >> 8) & 255,
      block & 255,
    ];
    List<int> u = hmac.convert([...salt, ...blockIndex]).bytes;
    List<int> mixed = List<int>.from(u);
    for (int i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (int j = 0; j < mixed.length; j++) {
        mixed[j] = mixed[j] ^ u[j];
      }
    }
    result.addAll(mixed);
  }
  return result.sublist(0, length);
}
