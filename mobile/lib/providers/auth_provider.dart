import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../core/storage/secure_storage.dart';
import '../models/user_model.dart';
import '../services/google_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient _api = ApiClient();
  final SecureStorageService _storage = SecureStorageService();

  bool isLoading = false;
  bool lastGoogleAccountNotFound = false;
  UserModel? user;
  String? token;
  String? error;

  bool get isAuthenticated => token != null && token!.isNotEmpty && user != null;

  AuthProvider({bool checkOnInit = true}) {
    if (checkOnInit) {
      checkInitialAuth();
    }
  }

  Future<void> checkInitialAuth() async {
    isLoading = true;
    notifyListeners();

    try {
      token = await _storage.getToken();
      user = await _storage.getUser();
    } catch (_) {
      token = null;
      user = null;
    } finally {
      isLoading = false;
      notifyListeners();
    }

    if (token != null && token!.isNotEmpty) {
      await refreshProfile();
    }
  }

  Future<void> refreshProfile() async {
    if (token == null || token!.isEmpty) return;
    try {
      final res = await _api.get(ApiEndpoints.me);
      if (res.statusCode == 200 && res.data is Map) {
        final raw = res.data['user'] ?? res.data['profile'] ?? res.data;
        if (raw is Map) {
          user = UserModel.fromJson(Map<String, dynamic>.from(raw));
          await _storage.saveUser(user!);
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  Future<bool> login(String email, String password) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final res = await _api.post(
        ApiEndpoints.login,
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      if (res.statusCode == 200 && res.data != null) {
        final data = res.data is Map ? res.data : {};
        token = data['token']?.toString() ?? '';
        final userRaw = data['user'] ?? data['profile'] ?? {};
        user = UserModel.fromJson(Map<String, dynamic>.from(userRaw));

        await _storage.saveToken(token!);
        await _storage.saveUser(user!);

        isLoading = false;
        error = null;
        notifyListeners();
        return true;
      } else {
        isLoading = false;
        error = res.data?['error']?.toString() ??
            'Login failed. Please check credentials.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      isLoading = false;
      error = ApiClient.extractErrorMessage(
        e,
        'Cannot connect to MCU server. Please ensure backend is running.',
      );
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> payload) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final res = await _api.post(ApiEndpoints.register, data: payload);
      if (res.statusCode == 200 || res.statusCode == 201) {
        isLoading = false;
        error = null;
        notifyListeners();
        return true;
      } else {
        isLoading = false;
        error = res.data?['error']?.toString() ?? 'Registration failed';
        notifyListeners();
        return false;
      }
    } catch (e) {
      isLoading = false;
      error = ApiClient.extractErrorMessage(e, 'Registration failed.');
      notifyListeners();
      return false;
    }
  }

  Future<bool> googleLogin({
    required String email,
    required String name,
    String? googleId,
    String? credential,
    String? picture,
    String mode = 'signin',
    String role = 'alumni',
    String? department,
    String? degree,
    String? campus,
    int? batchYear,
    String? currentRole,
    String? company,
    String? location,
    String? linkedinUrl,
    String? phone,
    bool? openToMentor,
  }) async {
    isLoading = true;
    lastGoogleAccountNotFound = false;
    error = null;
    notifyListeners();

    try {
      final cleanEmail = email.trim().toLowerCase();
      final payload = <String, dynamic>{
        'mode': mode,
        'email': cleanEmail,
        'name': name.trim(),
        'google_id': (googleId != null && googleId.trim().isNotEmpty)
            ? googleId.trim()
            : 'google_${cleanEmail.replaceAll(RegExp(r'[^a-zA-Z0-9]'), '_')}',
        'credential': ?credential?.trim(),
        'picture': ?picture?.trim(),
        if (mode == 'signup') 'role': role,
        if (department != null && department.trim().isNotEmpty)
          'department': department.trim(),
        if (degree != null && degree.trim().isNotEmpty) 'degree': degree.trim(),
        if (campus != null && campus.trim().isNotEmpty) 'campus': campus.trim(),
        if (batchYear != null && batchYear > 1980) 'batch_year': batchYear,
        if (currentRole != null && currentRole.trim().isNotEmpty)
          'current_role': currentRole.trim(),
        if (company != null && company.trim().isNotEmpty)
          'company': company.trim(),
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
        if (linkedinUrl != null && linkedinUrl.trim().isNotEmpty)
          'linkedin_url': linkedinUrl.trim(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        'open_to_mentor': ?openToMentor,
      };

      final res = await _api.post(ApiEndpoints.googleAuth, data: payload);

      if ((res.statusCode == 200 || res.statusCode == 201) && res.data != null) {
        final data = res.data is Map ? res.data : {};
        token = data['token']?.toString() ?? '';
        final mergedUser = <String, dynamic>{};
        if (data['profile'] is Map) {
          mergedUser.addAll(Map<String, dynamic>.from(data['profile']));
        }
        if (data['user'] is Map) {
          Map<String, dynamic>.from(data['user']).forEach((k, v) {
            if (v != null && (v is! String || v.isNotEmpty)) {
              mergedUser[k] = v;
            }
          });
        }
        user = UserModel.fromJson(mergedUser);

        await _storage.saveToken(token!);
        await _storage.saveUser(user!);

        isLoading = false;
        error = null;
        lastGoogleAccountNotFound = false;
        notifyListeners();
        return true;
      } else {
        isLoading = false;
        lastGoogleAccountNotFound = res.statusCode == 404;
        error = res.data?['error']?.toString() ?? 'Google Sign-In failed.';
        notifyListeners();
        return false;
      }
    } catch (e) {
      isLoading = false;
      if (e is DioException && e.response?.statusCode == 404) {
        lastGoogleAccountNotFound = true;
      }
      error = ApiClient.extractErrorMessage(
        e,
        'Cannot connect to MCU server for Google login.',
      );
      notifyListeners();
      return false;
    }
  }

  Future<Map<String, dynamic>> forgotPassword(String email) async {
    try {
      final res = await _api.post(
        ApiEndpoints.forgotPassword,
        data: {'email': email.trim()},
      );
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Verification OTP sent to your email.';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Could not send reset OTP. Please check your email and server connection.',
        ),
      };
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final res = await _api.post(
        ApiEndpoints.resetPassword,
        data: {
          'email': email.trim(),
          'otp': otp.trim(),
          'new_password': newPassword.trim(),
        },
      );
      final msg = (res.data is Map ? res.data['message'] : null)?.toString() ??
          'Password reset successfully!';
      return {'success': true, 'message': msg};
    } catch (e) {
      return {
        'success': false,
        'message': ApiClient.extractErrorMessage(
          e,
          'Invalid OTP or reset failed.',
        ),
      };
    }
  }

  Future<bool> updateProfile(Map<String, dynamic> payload) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final res = await _api.put(ApiEndpoints.updateProfile, data: payload);
      if (res.statusCode == 200 && res.data is Map) {
        final raw = res.data['user'] ?? res.data['profile'] ?? res.data;
        if (raw is Map) {
          user = UserModel.fromJson(Map<String, dynamic>.from(raw));
          await _storage.saveUser(user!);
        }
        isLoading = false;
        notifyListeners();
        return true;
      }
      isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      isLoading = false;
      error = ApiClient.extractErrorMessage(e, 'Profile update failed.');
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await GoogleAuthService.signOut();
    await _storage.clearAll();
    user = null;
    token = null;
    error = null;
    lastGoogleAccountNotFound = false;
    notifyListeners();
  }
}
