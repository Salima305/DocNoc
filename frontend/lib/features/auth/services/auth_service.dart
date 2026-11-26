import 'package:dio/dio.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/token_storage.dart';

import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/config/google_auth_config.dart';

class AuthService {
  static Future<Map<String, dynamic>> registerPatient({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await ApiClient.dio.post(
      '/auth/register/patient',
      data: {'name': name, 'email': email, 'password': password},
    );

    return response.data;
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/login',
        data: {'email': email, 'password': password},
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      final responseData = error.response?.data;

      String message = 'Unable to connect. Please try again.';

      if (responseData is Map) {
        message =
            responseData['message']?.toString() ??
            responseData['error']?.toString() ??
            message;
      } else if (error.response == null) {
        message =
            'Unable to connect to the server. Check your internet connection.';
      }

      throw Exception(message);
    }
  }

  static Future<Map<String, dynamic>> registerDoctor({
    required String name,
    required String email,
    required String password,
    required String phoneNumber,
    required String specialtyId,
    required String qualification,
    required String medicalLicenseNumber,
    int? experienceYears,
    required double consultationFee,
    String? clinicName,
    String? clinicAddress,
    String? bio,
  }) async {
    final response = await ApiClient.dio.post(
      '/auth/register/doctor',
      data: {
        'name': name,
        'email': email,
        'password': password,
        'phoneNumber': phoneNumber,
        'specialtyId': specialtyId,
        'qualification': qualification,
        'medicalLicenseNumber': medicalLicenseNumber,
        if (experienceYears != null) 'experienceYears': experienceYears,
        'consultationFee': consultationFee,
        if (clinicName != null && clinicName.trim().isNotEmpty)
          'clinicName': clinicName.trim(),
        if (clinicAddress != null && clinicAddress.trim().isNotEmpty)
          'clinicAddress': clinicAddress.trim(),
        if (bio != null && bio.trim().isNotEmpty) 'bio': bio.trim(),
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  // Initialize Google Sign-In only once.
  static Future<void>? _googleInitialization;

  static Future<void> _initializeGoogleSignIn() {
    return _googleInitialization ??= GoogleSignIn.instance.initialize(
      serverClientId: GoogleAuthConfig.webClientId,
    );
  }

  // Authenticate with Google, then exchange the ID token with DocNoc.
  static Future<Map<String, dynamic>> signInWithGoogle() async {
    await _initializeGoogleSignIn();

    final GoogleSignInAccount account = await GoogleSignIn.instance
        .authenticate();

    final String? idToken = account.authentication.idToken;

    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google did not provide an ID token.');
    }

    return googleLogin(idToken: idToken);
  }

  // Sign in using Google and exchange the Google ID token
  // for DocNoc access and refresh tokens.
  static Future<Map<String, dynamic>> googleLogin({
    required String idToken,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/google',
        data: {'idToken': idToken},
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      throw Exception(_extractErrorMessage(error));
    }
  }

  // Link a Google account to the currently logged-in DocNoc account.
  static Future<Map<String, dynamic>> linkGoogleAccount() async {
    try {
      // Initialize Google Sign-In if it has not already been initialized.
      await _initializeGoogleSignIn();

      // Ask the user to authenticate with their Google account.
      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate();

      // Obtain the Google ID token.
      final String? idToken = account.authentication.idToken;

      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google did not provide an ID token.');
      }

      // Send the Google ID token to the authenticated backend endpoint.
      // ApiClient automatically attaches the existing DocNoc access token.
      final response = await ApiClient.dio.post(
        '/auth/google/link',
        data: {'idToken': idToken},
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      throw Exception(_extractErrorMessage(error));
    }
  }

  static Future<void> logout() async {
    final tokenStorage = TokenStorage();

    final refreshToken = await tokenStorage.getRefreshToken();

    try {
      if (refreshToken != null && refreshToken.isNotEmpty) {
        await ApiClient.dio.post(
          '/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (error) {
      // Continue with local logout if the server is unreachable.
    } finally {
      await tokenStorage.clearSession();
    }
  }

  // Extract useful messages from backend errors.
  static String _extractErrorMessage(DioException error) {
    final responseData = error.response?.data;

    if (responseData is Map) {
      final errors = responseData['errors'];

      if (errors is List && errors.isNotEmpty && errors.first is Map) {
        final validationMessage = errors.first['message']?.toString();

        if (validationMessage != null && validationMessage.isNotEmpty) {
          return validationMessage;
        }
      }

      return responseData['message']?.toString() ??
          responseData['error']?.toString() ??
          'Something went wrong. Please try again.';
    }

    if (error.response == null) {
      return 'Unable to connect to the server. Check your internet connection.';
    }

    return 'Request failed. Please try again.';
  }

  // Request password reset OTP.
  static Future<Map<String, dynamic>> forgotPassword({
    required String email,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/forgot-password',
        data: {'email': email.trim()},
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      throw Exception(_extractErrorMessage(error));
    }
  }

  // Verify OTP and reset password.
  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    try {
      final response = await ApiClient.dio.post(
        '/auth/reset-password',
        data: {
          'email': email.trim(),
          'otp': otp.trim(),
          'newPassword': newPassword,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (error) {
      throw Exception(_extractErrorMessage(error));
    }
  }
}
