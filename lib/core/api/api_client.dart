import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

import '../constants/api_constants.dart';

class ApiClient {
  static const String _baseUrl = ApiConstants.apiUrl;
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  late Dio _dio;
  static ApiClient? _instance;

  ApiClient._internal() {
    print('🌐 [API] Base URL configured: $_baseUrl');
    
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      validateStatus: (status) {
        return status! < 500;
      },
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final path = options.path.toLowerCase();
        final isPublicEndpoint = path.contains('/auth/register') || 
                                 path.contains('/auth/login') ||
                                 path.contains('/auth/send-otp') ||
                                 path.contains('/auth/verify-otp') ||
                                 path.contains('/auth/token/refresh');
        
        print('🌐 [API] Request: ${options.method} ${options.path}');
        print('🌐 [API] Is public endpoint: $isPublicEndpoint');
        
        if (!isPublicEndpoint) {
          final token = await _getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
            print('🔑 [API] Authorization header added');
            print('🔑 [API] Token preview: ${token.substring(0, token.length > 30 ? 30 : token.length)}...');
          } else {
            print('⚠️ [API] No token found for protected endpoint: ${options.path}');
            print('⚠️ [API] This will likely result in 401 Unauthorized');
          }
        } else {
          print('🔓 [API] Public endpoint - no token needed');
        }
        
        print('📤 [API] Final request headers:');
        options.headers.forEach((key, value) {
          if (key.toLowerCase() == 'authorization') {
            print('   $key: Bearer ${value.toString().substring(7, value.toString().length > 37 ? 37 : value.toString().length)}...');
          } else {
            print('   $key: $value');
          }
        });
        return handler.next(options);
      },
      onError: (error, handler) async {
        if (error.response?.statusCode == 401) {
          if (error.requestOptions.path.contains('/auth/token/refresh/')) {
            await clearTokens();
            return handler.next(error);
          }
          final refreshed = await _refreshToken();
          if (refreshed) {
            final token = await _getToken();
            if (token != null) {
              error.requestOptions.headers['Authorization'] = 'Bearer $token';
              final response = await _dio.fetch(error.requestOptions);
              return handler.resolve(response);
            }
          }
        }
        return handler.next(error);
      },
    ));
  }

  factory ApiClient() {
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    if (token == null) {
      print('⚠️ [API] _getToken() returned null - no token in SharedPreferences');
    } else {
      print('✅ [API] _getToken() retrieved token (length: ${token.length})');
    }
    return token;
  }

  Future<bool> _refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString(_refreshTokenKey);
      if (refreshToken == null) return false;

      final response = await _dio.post(
        '/auth/token/refresh/',
        data: {'refresh': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['access'] as String;
        await prefs.setString(_tokenKey, newToken);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<void> saveTokens(String accessToken, String refreshToken) async {
    print('💾 [API] Saving tokens to SharedPreferences');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, accessToken);
    await prefs.setString(_refreshTokenKey, refreshToken);
    
    final savedAccess = await prefs.getString(_tokenKey);
    final savedRefresh = await prefs.getString(_refreshTokenKey);
    print('✅ [API] Access token saved: ${savedAccess != null}');
    print('✅ [API] Refresh token saved: ${savedRefresh != null}');
    if (savedAccess != null) {
      print('✅ [API] Access token preview: ${savedAccess.substring(0, savedAccess.length > 20 ? 20 : savedAccess.length)}...');
    }
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  Future<String?> getToken() => _getToken();
}

