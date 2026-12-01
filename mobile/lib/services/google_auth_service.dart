import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ExtractedEmailProfile {
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String googleId;
  final String? picture;
  final String? credential;

  const ExtractedEmailProfile({
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.googleId,
    this.picture,
    this.credential,
  });
}

enum GoogleNativeSignInStatus { success, canceled, error }

class GoogleNativeSignInResult {
  final GoogleNativeSignInStatus status;
  final ExtractedEmailProfile? profile;
  final String? message;

  const GoogleNativeSignInResult({
    required this.status,
    this.profile,
    this.message,
  });
}

/// Official Google Sign-In service (`google_sign_in` Credential Manager) that
/// launches Google's default in-app Auth dialog and verifies the returned
/// Google ID token & profile claims against the MCU Alumni Portal backend.
class GoogleAuthService {
  GoogleAuthService._();

  static const String googleWebClientId =
      '91867510570-ej6713tiis633ougc3o1ckekrreot842.apps.googleusercontent.com';

  static Future<void>? _initFuture;

  @visibleForTesting
  static Future<GoogleNativeSignInResult> Function()? testSignInOverride;

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  static const Set<String> _restrictedAdminEmails = {
    'admin@mcu.ac.in',
    'registrar@mcu.ac.in',
    'vc@mcu.ac.in',
  };

  static const Set<String> _commonTypoDomains = {
    'gmial.com',
    'gmal.com',
    'gamil.com',
    'gnail.com',
    'gmail.con',
    'gmail.co',
    'gmail.cm',
    'googlemal.com',
  };

  static Future<void> _ensureInitialized() async {
    _initFuture ??= GoogleSignIn.instance.initialize(
      serverClientId: googleWebClientId,
    );
    try {
      await _initFuture;
    } catch (_) {
      _initFuture = null;
      rethrow;
    }
  }

  /// Launches Google's default in-app Auth bottom-sheet dialog via Android
  /// Credential Manager / `GoogleSignIn.instance.authenticate()`.
  static Future<GoogleNativeSignInResult> signInWithDefaultGoogleDialog({
    bool isHindi = false,
  }) async {
    if (testSignInOverride != null) {
      return testSignInOverride!();
    }

    try {
      await _ensureInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        return GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.error,
          message: isHindi
              ? 'इस डिवाइस पर Google साइन-इन उपलब्ध नहीं है।'
              : 'Google Sign-In is not supported on this device.',
        );
      }

      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final profile = buildProfileFromGoogleAccount(
        email: account.email,
        displayName: account.displayName,
        id: account.id,
        photoUrl: account.photoUrl,
        idToken: account.authentication.idToken,
      );

      final validationError = validateGoogleEmail(
        profile.email,
        isHindi: isHindi,
      );
      if (validationError != null) {
        return GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.error,
          message: validationError,
        );
      }

      return GoogleNativeSignInResult(
        status: GoogleNativeSignInStatus.success,
        profile: profile,
      );
    } on GoogleSignInException catch (e) {
      debugPrint(
        '[GoogleAuthService] GoogleSignInException code=${e.code} desc=${e.description} details=${e.details}',
      );
      if (e.code == GoogleSignInExceptionCode.canceled ||
          e.code == GoogleSignInExceptionCode.interrupted) {
        return GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.canceled,
          message: e.description,
        );
      }
      if (e.code == GoogleSignInExceptionCode.clientConfigurationError ||
          e.code == GoogleSignInExceptionCode.providerConfigurationError) {
        return GoogleNativeSignInResult(
          status: GoogleNativeSignInStatus.error,
          message: isHindi
              ? 'Google साइन-इन कॉन्फ़िगरेशन पूरा नहीं है (Cloud Console में Android SHA-1 जोड़ें)।'
              : 'Google Sign-In configuration error. Add Android package SHA-1 in Google Cloud Console.',
        );
      }
      return GoogleNativeSignInResult(
        status: GoogleNativeSignInStatus.error,
        message: (e.description?.trim().isNotEmpty == true)
            ? e.description!.trim()
            : (isHindi
                ? 'Google साइन-इन विफल रहा।'
                : 'Google Sign-In failed. Please try again.'),
      );
    } catch (e) {
      debugPrint('[GoogleAuthService] Unexpected error: $e');
      return GoogleNativeSignInResult(
        status: GoogleNativeSignInStatus.error,
        message: isHindi
            ? 'Google साइन-इन प्रारंभ नहीं हो सका।'
            : 'Could not start Google Sign-In: $e',
      );
    }
  }

  /// Signs out from Google Credential Manager state safely when logging out.
  static Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }

  /// Converts a [GoogleSignInAccount] payload into [ExtractedEmailProfile].
  static ExtractedEmailProfile buildProfileFromGoogleAccount({
    required String email,
    String? displayName,
    String? id,
    String? photoUrl,
    String? idToken,
  }) {
    final cleanEmail = email.trim().toLowerCase();
    final fallback = extractPersonalDetailsFromEmail(cleanEmail);
    final rawName = (displayName ?? '').trim();

    String firstName = fallback.firstName;
    String lastName = fallback.lastName;
    String fullName = fallback.fullName;

    if (rawName.isNotEmpty) {
      fullName = rawName;
      final parts = rawName.split(RegExp(r'\s+'));
      firstName = parts.first;
      lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    }

    final cleanId = (id ?? '').trim();
    final cleanPhoto = (photoUrl ?? '').trim();
    final cleanToken = (idToken ?? '').trim();

    return ExtractedEmailProfile(
      email: cleanEmail,
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      googleId: cleanId.isNotEmpty ? cleanId : fallback.googleId,
      picture: cleanPhoto.isNotEmpty ? cleanPhoto : null,
      credential: cleanToken.isNotEmpty ? cleanToken : null,
    );
  }

  /// Validates the Google email strictly before calling the backend.
  /// Returns a localized error string if invalid, or `null` when valid.
  static String? validateGoogleEmail(String raw, {bool isHindi = false}) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return isHindi
          ? 'कृपया अपना Google ईमेल पता दर्ज करें।'
          : 'Please enter your Google email address.';
    }
    if (trimmed.contains(' ')) {
      return isHindi
          ? 'ईमेल पते में स्पेस नहीं होना चाहिए।'
          : 'Email address cannot contain spaces.';
    }
    final normalized = trimmed.toLowerCase();
    if (!_emailRegex.hasMatch(normalized)) {
      return isHindi
          ? 'कृपया मान्य ईमेल दर्ज करें (जैसे yourname@gmail.com)।'
          : 'Please enter a valid email address (e.g. yourname@gmail.com).';
    }
    final domain = normalized.split('@').last;
    if (_commonTypoDomains.contains(domain)) {
      return isHindi
          ? 'डोमेन स्पेलिंग जांचें — क्या आपका मतलब @gmail.com था?'
          : 'Check domain spelling — did you mean @gmail.com?';
    }
    if (_restrictedAdminEmails.contains(normalized)) {
      return isHindi
          ? 'प्रशासक (Admin) खातों के लिए ईमेल और पासवर्ड से लॉगिन करें।'
          : 'Administrator accounts must sign in using Email & Password.';
    }
    return null;
  }

  /// Extracts fallback First Name, Last Name, and Full Name from an email
  /// handle when Google's profile display name is empty.
  static ExtractedEmailProfile extractPersonalDetailsFromEmail(String rawEmail) {
    final cleanEmail = rawEmail.trim().toLowerCase();
    final localPart = cleanEmail.split('@').first;

    final camelSplit = localPart.replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (m) => '${m.group(1)} ${m.group(2)}',
    );
    final rawTokens = camelSplit
        .replaceAll(RegExp(r'[^a-zA-Z]+'), ' ')
        .trim()
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 2 || (t.length == 1 && camelSplit.contains(' ')))
        .toList();

    final formattedTokens = rawTokens.map((word) {
      final lower = word.toLowerCase();
      return '${lower[0].toUpperCase()}${lower.substring(1)}';
    }).toList();

    final String firstName;
    final String lastName;
    if (formattedTokens.isEmpty) {
      firstName = 'MCU';
      lastName = 'Member';
    } else if (formattedTokens.length == 1) {
      firstName = formattedTokens.first;
      lastName = '';
    } else {
      firstName = formattedTokens.first;
      lastName = formattedTokens.sublist(1).join(' ');
    }

    final fullName = [firstName, if (lastName.isNotEmpty) lastName].join(' ');
    final googleId =
        'google_oauth_${cleanEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}';

    return ExtractedEmailProfile(
      email: cleanEmail,
      firstName: firstName,
      lastName: lastName,
      fullName: fullName,
      googleId: googleId,
    );
  }
}
