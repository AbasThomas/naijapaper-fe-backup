import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/auth_api_service.dart';
import '../domain/auth_user.dart';

/// AuthRepository — Handles all authentication operations
class AuthRepository {
  final AuthApiService _authService;
  final FlutterSecureStorage _secureStorage;

  AuthRepository({
    AuthApiService? authService,
    FlutterSecureStorage? secureStorage,
  })  : _authService = authService ?? AuthApiService(DioClient.instance),
        _secureStorage = secureStorage ?? const FlutterSecureStorage();

  /// Send OTP to phone number or email
  Future<void> sendOtp({
    required String identifier,
    required String type,
  }) async {
    await _authService.sendOtp(
      identifier: identifier,
      type: type,
    );
  }

  /// Verify OTP and get tokens
  Future<AuthUser> verifyOtp({
    required String identifier,
    required String otp,
    required String type,
  }) async {
    final response = await _authService.verifyOtp(
      identifier: identifier,
      otp: otp,
      type: type,
    );

    await _saveTokens(response.accessToken, response.refreshToken);
    
    // Fetch full user data
    return await getCurrentUser();
  }

  /// Google OAuth sign in
  Future<AuthUser> googleSignIn(String idToken) async {
    final response = await _authService.googleSignIn(idToken);
    await _saveTokens(response.accessToken, response.refreshToken);
    return await getCurrentUser();
  }

  /// Apple Sign In
  Future<AuthUser> appleSignIn(String idToken, {String? fullName}) async {
    final response = await _authService.appleSignIn(
      idToken: idToken,
      fullName: fullName,
    );
    await _saveTokens(response.accessToken, response.refreshToken);
    return await getCurrentUser();
  }

  /// Get current user
  Future<AuthUser> getCurrentUser() async {
    return await _authService.getCurrentUser();
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await _secureStorage.read(key: ApiConstants.accessTokenKey);
    return token != null;
  }

  /// Logout
  Future<void> logout() async {
    try {
      await _authService.logout();
    } catch (e) {
      // Continue with local logout even if API call fails
    }
    await _clearTokens();
  }

  /// Save tokens to secure storage
  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await _secureStorage.write(
      key: ApiConstants.accessTokenKey,
      value: accessToken,
    );
    await _secureStorage.write(
      key: ApiConstants.refreshTokenKey,
      value: refreshToken,
    );
  }

  /// Clear all tokens
  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: ApiConstants.accessTokenKey);
    await _secureStorage.delete(key: ApiConstants.refreshTokenKey);
    await _secureStorage.delete(key: ApiConstants.userIdKey);
  }
}
