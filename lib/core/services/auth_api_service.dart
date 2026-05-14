import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../network/dio_client.dart';
import '../../features/auth/domain/auth_user.dart';

/// API service for authentication
/// Handles OTP (phone/email), Google, and Apple sign-in
class AuthApiService {
  final DioClient _dioClient;

  AuthApiService(this._dioClient);

  /// Send OTP to phone number or email
  /// 
  /// Parameters:
  /// - identifier: Phone number (e.g., '+2348012345678') or email
  /// - type: 'phone' or 'email'
  Future<void> sendOtp({
    required String identifier,
    required String type,
  }) async {
    try {
      await _dioClient.post(
        '/auth/send-otp',
        data: {
          if (type == 'phone') 'phone': identifier,
          if (type == 'email') 'email': identifier,
        },
      );
      debugPrint('[AuthApiService] OTP sent to $identifier');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Verify OTP and get authentication tokens
  /// 
  /// Parameters:
  /// - identifier: Phone number or email
  /// - otp: 6-digit OTP code
  /// - type: 'phone' or 'email'
  /// 
  /// Returns: AuthResponse with tokens and user data
  Future<AuthResponse> verifyOtp({
    required String identifier,
    required String otp,
    required String type,
  }) async {
    try {
      final response = await _dioClient.post(
        '/auth/verify-otp',
        data: {
          if (type == 'phone') 'phone': identifier,
          if (type == 'email') 'email': identifier,
          'otp': otp,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Google OAuth sign-in
  /// 
  /// Parameters:
  /// - idToken: Google ID token from google_sign_in package
  Future<AuthResponse> googleSignIn(String idToken) async {
    try {
      final response = await _dioClient.post(
        '/auth/google',
        data: {'idToken': idToken},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Apple Sign-In
  /// 
  /// Parameters:
  /// - idToken: Apple ID token from sign_in_with_apple package
  /// - fullName: Optional full name (only provided on first sign-in)
  Future<AuthResponse> appleSignIn({
    required String idToken,
    String? fullName,
  }) async {
    try {
      final response = await _dioClient.post(
        '/auth/apple',
        data: {
          'idToken': idToken,
          if (fullName != null) 'fullName': fullName,
        },
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Refresh access token using refresh token
  Future<AuthResponse> refreshToken(String refreshToken) async {
    try {
      final response = await _dioClient.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Get current authenticated user
  Future<AuthUser> getCurrentUser() async {
    try {
      final response = await _dioClient.post('/auth/me');
      return AuthUser.fromJson(response.data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Logout (blacklist current token)
  Future<void> logout() async {
    try {
      await _dioClient.post('/auth/logout');
      debugPrint('[AuthApiService] Logged out successfully');
    } on DioException catch (e) {
      // Continue with local logout even if API call fails
      debugPrint('[AuthApiService] Logout API call failed: ${e.message}');
    }
  }

  Exception _handleError(DioException e) {
    if (e.response?.statusCode == 401) {
      return Exception('Invalid credentials');
    }
    if (e.response?.statusCode == 429) {
      return Exception('Too many requests. Please wait a moment.');
    }
    if (e.response?.data != null && e.response!.data['message'] != null) {
      return Exception(e.response!.data['message']);
    }
    return Exception(e.message ?? 'Authentication error');
  }
}

/// Authentication response model
class AuthResponse {
  final String accessToken;
  final String refreshToken;
  final String userId;
  final AuthUser? user;

  AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
    this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String,
      userId: json['userId'] as String,
      user: json['user'] != null 
          ? AuthUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'userId': userId,
      if (user != null) 'user': user!.toJson(),
    };
  }
}
