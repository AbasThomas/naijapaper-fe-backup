import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/api_constants.dart';

/// JwtInterceptor — Auto-refresh JWT on 401 responses
class JwtInterceptor extends Interceptor {
  final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  JwtInterceptor(this._dio, this._secureStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip auth header only for public auth endpoints (login/signup)
    final publicAuthEndpoints = [
      '/auth/send-otp',
      '/auth/verify-otp',
      '/auth/google',
      '/auth/apple',
      '/auth/refresh',
    ];
    
    final isPublicEndpoint = publicAuthEndpoints.any(
      (endpoint) => options.path.contains(endpoint),
    );
    
    if (isPublicEndpoint) {
      return handler.next(options);
    }

    // Add access token to headers for protected endpoints
    final accessToken = await _secureStorage.read(key: ApiConstants.accessTokenKey);
    if (accessToken != null) {
      options.headers['Authorization'] = 'Bearer $accessToken';
    }

    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    // Only handle 401 Unauthorized errors
    if (err.response?.statusCode != 401) {
      return handler.next(err);
    }

    // Skip refresh for public auth endpoints
    final publicAuthEndpoints = [
      '/auth/send-otp',
      '/auth/verify-otp',
      '/auth/google',
      '/auth/apple',
      '/auth/refresh',
    ];
    
    final isPublicEndpoint = publicAuthEndpoints.any(
      (endpoint) => err.requestOptions.path.contains(endpoint),
    );
    
    if (isPublicEndpoint) {
      return handler.next(err);
    }

    try {
      // Attempt to refresh the token
      final refreshToken = await _secureStorage.read(key: ApiConstants.refreshTokenKey);
      
      if (refreshToken == null) {
        // No refresh token available — user needs to log in again
        await _clearTokens();
        return handler.next(err);
      }

      // Call refresh endpoint
      final response = await _dio.post(
        ApiConstants.refreshToken,
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {'Authorization': 'Bearer $refreshToken'},
        ),
      );

      // Save new tokens
      final newAccessToken = response.data['accessToken'] as String;
      final newRefreshToken = response.data['refreshToken'] as String?;
      
      await _secureStorage.write(
        key: ApiConstants.accessTokenKey,
        value: newAccessToken,
      );
      
      if (newRefreshToken != null) {
        await _secureStorage.write(
          key: ApiConstants.refreshTokenKey,
          value: newRefreshToken,
        );
      }

      // Retry the original request with new token
      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $newAccessToken';
      
      final cloneReq = await _dio.fetch(opts);
      return handler.resolve(cloneReq);
      
    } catch (e) {
      // Refresh failed — clear tokens and force re-login
      await _clearTokens();
      return handler.next(err);
    }
  }

  /// Clear all stored tokens
  Future<void> _clearTokens() async {
    await _secureStorage.delete(key: ApiConstants.accessTokenKey);
    await _secureStorage.delete(key: ApiConstants.refreshTokenKey);
    await _secureStorage.delete(key: ApiConstants.userIdKey);
  }
}
