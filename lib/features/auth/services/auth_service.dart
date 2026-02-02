import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/models/user_model.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    required String passwordConfirm,
  }) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/register/',
        data: {
          'username': username,
          'email': email,
          'password': password,
          'password_confirm': passwordConfirm,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      if (response.statusCode == 201) {
        final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
        final accessToken = response.data['access'] as String;
        final refreshToken = response.data['refresh'] as String;

        await _apiClient.saveTokens(accessToken, refreshToken);

        return {
          'success': true,
          'user': user,
        };
      }

      return {
        'success': false,
        'error': response.data ?? {'message': 'Registration failed'},
      };
    } on DioException catch (e) {
      String errorMessage = 'Registration failed';
      if (e.response != null) {
        final errorData = e.response!.data;
        if (errorData is Map) {
          final errors = <String>[];
          errorData.forEach((key, value) {
            if (value is List) {
              errors.addAll(value.map((v) => v.toString()));
            } else {
              errors.add(value.toString());
            }
          });
          errorMessage = errors.join(', ');
        } else if (errorData is String) {
          errorMessage = errorData;
        }
      }
      return {
        'success': false,
        'error': errorMessage,
      };
    } catch (e) {
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    print('🔐 [AUTH] Login attempt started');
    print('📧 [AUTH] Email: $email');
    print('🔑 [AUTH] Password length: ${password.length}');
    
    try {
      print('🌐 [AUTH] Sending login request to /auth/login/');
      final response = await _apiClient.dio.post(
        '/auth/login/',
        data: {
          'email': email,
          'password': password,
        },
        options: Options(
          headers: {
            'Content-Type': 'application/json',
          },
        ),
      );

      print('✅ [AUTH] Response received - Status: ${response.statusCode}');
      print('📦 [AUTH] Response data: ${response.data}');

      if (response.statusCode == 200) {
        final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
        final accessToken = response.data['access'] as String;
        final refreshToken = response.data['refresh'] as String;

        print('👤 [AUTH] User parsed - ID: ${user.id}, Email: ${user.email}, Username: ${user.username}');
        print('🎫 [AUTH] Access token received (length: ${accessToken.length})');
        print('🎫 [AUTH] Refresh token received (length: ${refreshToken.length})');

        await _apiClient.saveTokens(accessToken, refreshToken);
        print('💾 [AUTH] Tokens saved to SharedPreferences');

        final savedToken = await _apiClient.getToken();
        print('✅ [AUTH] Token verification - Saved token exists: ${savedToken != null}');
        if (savedToken != null) {
          print('✅ [AUTH] Token preview: ${savedToken.substring(0, savedToken.length > 20 ? 20 : savedToken.length)}...');
        }

        return {
          'success': true,
          'user': user,
        };
      }

      print('❌ [AUTH] Login failed - Status: ${response.statusCode}');
      print('❌ [AUTH] Error data: ${response.data}');
      return {
        'success': false,
        'error': response.data ?? {'message': 'Login failed'},
      };
    } on DioException catch (e) {
      print('❌ [AUTH] DioException caught');
      print('❌ [AUTH] Error type: ${e.type}');
      print('❌ [AUTH] Error message: ${e.message}');
      print('❌ [AUTH] Request URL: ${e.requestOptions.uri}');
      
      String errorMessage = 'Login failed';
      
      if (e.type == DioExceptionType.connectionTimeout || 
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage = 'Connection timeout. Please check:\n'
            '1. Django server is running (python manage.py runserver)\n'
            '2. Server is accessible at the configured URL\n'
            '3. No firewall blocking the connection';
        print('⏱️ [AUTH] Connection timeout detected');
        print('💡 [AUTH] Make sure Django server is running on port 8000');
      } else if (e.type == DioExceptionType.connectionError) {
        errorMessage = 'Cannot connect to server. Please check:\n'
            '1. Django server is running\n'
            '2. Correct URL is configured\n'
            '3. Network connection is active';
        print('🔌 [AUTH] Connection error detected');
      } else if (e.response != null) {
        print('❌ [AUTH] Response status: ${e.response!.statusCode}');
        print('❌ [AUTH] Response data: ${e.response!.data}');
        print('❌ [AUTH] Response headers: ${e.response!.headers}');
        
        final errorData = e.response!.data;
        if (errorData is Map && errorData.containsKey('error')) {
          errorMessage = errorData['error'].toString();
        } else if (errorData is Map) {
          final errors = <String>[];
          errorData.forEach((key, value) {
            if (value is List) {
              errors.addAll(value.map((v) => v.toString()));
            } else {
              errors.add(value.toString());
            }
          });
          errorMessage = errors.join(', ');
        } else if (errorData is String) {
          errorMessage = errorData;
        }
      }
      print('❌ [AUTH] Final error message: $errorMessage');
      return {
        'success': false,
        'error': errorMessage,
      };
    } catch (e) {
      print('❌ [AUTH] Unexpected error: $e');
      print('❌ [AUTH] Error stack: ${StackTrace.current}');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> sendOtp(String email) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/send-otp/',
        data: {'email': email},
      );
      if (response.statusCode == 200) {
        return {'success': true};
      } else {
        return {'success': false, 'error': response.data['error'] ?? 'Failed to send OTP'};
      }
    } on DioException catch (e) {
       return {'success': false, 'error': e.response?.data['error'] ?? 'Failed to send OTP'};
    } catch (e) {
        return {'success': false, 'error': e.toString()};
    }
  }

  Future<Map<String, dynamic>> verifyOtp(String email, String otp) async {
    try {
      final response = await _apiClient.dio.post(
        '/auth/verify-otp/',
        data: {'email': email, 'otp': otp},
      );
      if (response.statusCode == 200) {
         final user = UserModel.fromJson(response.data['user'] as Map<String, dynamic>);
        final accessToken = response.data['access'] as String;
        final refreshToken = response.data['refresh'] as String;

        await _apiClient.saveTokens(accessToken, refreshToken);
        return {'success': true, 'user': user};
      } else {
         return {'success': false, 'error': response.data['error'] ?? 'Invalid OTP'};
      }
    } on DioException catch (e) {
       String errorMessage = 'Verification failed';
       if (e.response != null && e.response!.data is Map) {
         errorMessage = e.response!.data['error'] ?? errorMessage;
       }
       return {'success': false, 'error': errorMessage};
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  Future<void> logout() async {
    await _apiClient.clearTokens();
  }

  Future<UserModel?> getProfile() async {
    print('👤 [AUTH] Getting user profile...');
    try {
      final token = await _apiClient.getToken();
      print('🎫 [AUTH] Current token exists: ${token != null}');
      if (token != null) {
        print('🎫 [AUTH] Token preview: ${token.substring(0, token.length > 30 ? 30 : token.length)}...');
      }
      
      final response = await _apiClient.dio.get(
        '/auth/profile/',
        options: Options(
          headers: {
            'Accept': 'application/json',
          },
          followRedirects: false,
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      
      print('📥 [AUTH] Profile response - Status: ${response.statusCode}');
      print('📦 [AUTH] Profile response data: ${response.data}');
      
      if (response.statusCode == 200) {
        final user = UserModel.fromJson(response.data as Map<String, dynamic>);
        print('✅ [AUTH] Profile retrieved - User ID: ${user.id}, Email: ${user.email}');
        return user;
      } else {
        print('❌ [AUTH] Profile request failed - Status: ${response.statusCode}');
        if (response.statusCode == 401) {
          print('🔒 [AUTH] Unauthorized - clearing tokens');
          await logout();
        }
      }
      return null;
    } on DioException catch (e) {
      print('❌ [AUTH] DioException in getProfile');
      print('❌ [AUTH] Error type: ${e.type}');
      print('❌ [AUTH] Error message: ${e.message}');
      if (e.response != null) {
        print('❌ [AUTH] Response status: ${e.response!.statusCode}');
        print('❌ [AUTH] Response data: ${e.response!.data}');
      }
      if (e.response?.statusCode == 401) {
        print('🔒 [AUTH] Unauthorized - clearing tokens');
        await logout();
      }
      return null;
    } catch (e) {
      print('❌ [AUTH] Unexpected error in getProfile: $e');
      return null;
    }
  }

  Future<UserModel?> uploadProfilePicture(String filePath) async {
    try {
      final formData = FormData.fromMap({
        'profile_picture': await MultipartFile.fromFile(filePath),
      });

      final response = await _apiClient.dio.patch(
        '/auth/profile/',
        data: formData,
      );

      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      print('❌ [AUTH] Error uploading profile picture: $e');
      if (e is DioException) {
         print('❌ [AUTH] Response: ${e.response?.data}');
      }
      return null;
    }
  }

  Future<bool> isAuthenticated() async {
    final token = await _apiClient.getToken();
    return token != null && token.isNotEmpty;
  }
}

