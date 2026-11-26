import 'dart:io';

import 'package:dio/dio.dart';

import 'token_storage.dart';

class ApiClient {
  ApiClient._();

  static String get baseUrl {
    if (const bool.fromEnvironment('dart.vm.product')) {
      return 'https://doctor-appointment-mvp.onrender.com/api';
    }

    if (Platform.isAndroid) {
      return 'http://10.0.2.2:5000/api';
    }

    return 'http://localhost:5000/api';
  }

  static final TokenStorage _tokenStorage = TokenStorage();

  // Separate Dio instance: refresh requests must not trigger
  // the normal authentication interceptor.
  static final Dio _refreshDio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  // Prevent multiple simultaneous refresh requests.
  static Future<String?>? _refreshFuture;

  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: baseUrl,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final token = await _tokenStorage.getToken();

              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }

              handler.next(options);
            },

            onError: (error, handler) async {
              final request = error.requestOptions;

              final isUnauthorized = error.response?.statusCode == 401;
              final alreadyRetried =
                  request.extra['retriedAfterRefresh'] == true;
              final isRefreshRequest = request.path.contains('/auth/refresh');

              if (!isUnauthorized || alreadyRetried || isRefreshRequest) {
                handler.next(error);
                return;
              }

              final newAccessToken = await _getNewAccessToken();

              if (newAccessToken == null) {
                handler.next(error);
                return;
              }

              // Update the original request with the new access token.
              request.headers['Authorization'] = 'Bearer $newAccessToken';
              request.extra['retriedAfterRefresh'] = true;

              try {
                final response = await dio.fetch(request);
                handler.resolve(response);
              } on DioException catch (retryError) {
                handler.next(retryError);
              }
            },
          ),
        );

  static Future<String?> _getNewAccessToken() async {
    if (_refreshFuture != null) {
      return _refreshFuture!;
    }

    final future = _performRefresh();
    _refreshFuture = future;

    try {
      return await future;
    } finally {
      _refreshFuture = null;
    }
  }

  static Future<String?> _performRefresh() async {
    final refreshToken = await _tokenStorage.getRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      await _tokenStorage.clearSession();
      return null;
    }

    try {
      final response = await _refreshDio.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final responseData = Map<String, dynamic>.from(response.data as Map);

      final data = Map<String, dynamic>.from(responseData['data'] as Map);

      final newAccessToken = data['accessToken'] as String;
      final newRefreshToken = data['refreshToken'] as String;

      await _tokenStorage.saveToken(newAccessToken);
      await _tokenStorage.saveRefreshToken(newRefreshToken);

      return newAccessToken;
    } on DioException catch (error) {
      // Clear the session only when the refresh token is rejected.
      if (error.response?.statusCode == 401) {
        await _tokenStorage.clearSession();
      }

      return null;
    } catch (_) {
      return null;
    }
  }
}
