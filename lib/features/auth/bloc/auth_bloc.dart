import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../services/auth_service.dart';
import '../../../core/models/user_model.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService = AuthService();

  AuthBloc() : super(AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<AuthLoginRequested>(_onAuthLoginRequested);
    on<AuthRegisterRequested>(_onAuthRegisterRequested);
    on<AuthLogoutRequested>(_onAuthLogoutRequested);
    on<AuthProfilePictureUpdated>(_onAuthProfilePictureUpdated);
    on<AuthSendOtpRequested>(_onAuthSendOtpRequested);
    on<AuthVerifyOtpRequested>(_onAuthVerifyOtpRequested);
  }

  // ... (existing handlers) ...

  Future<void> _onAuthProfilePictureUpdated(
    AuthProfilePictureUpdated event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state is AuthAuthenticated ? (state as AuthAuthenticated).user : null;
    if (currentUser == null) return;

    emit(AuthLoading());
    final updatedUser = await _authService.uploadProfilePicture(event.filePath);
    
    if (updatedUser != null) {
      emit(AuthAuthenticated(updatedUser));
    } else {
      emit(AuthError("Failed to update profile picture"));
      // Re-emit authenticated state with old user data if failed
      emit(AuthAuthenticated(currentUser)); 
    }
  }

  // ... (rest of the file)

  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final isAuthenticated = await _authService.isAuthenticated();
    if (isAuthenticated) {
      final user = await _authService.getProfile();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(AuthUnauthenticated());
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onAuthLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    print('🔄 [BLOC] AuthLoginRequested event received');
    print('📧 [BLOC] Email: ${event.email}');
    emit(AuthLoading());
    print('⏳ [BLOC] Emitted AuthLoading state');
    
    final result = await _authService.login(
      email: event.email,
      password: event.password,
    );

    print('📊 [BLOC] Login result received');
    print('✅ [BLOC] Success: ${result['success']}');
    
    if (result['success'] == true) {
      final user = result['user'] as UserModel;
      print('👤 [BLOC] User authenticated - ID: ${user.id}, Email: ${user.email}');
      emit(AuthAuthenticated(user));
      print('✅ [BLOC] Emitted AuthAuthenticated state');
    } else {
      final error = result['error']?.toString() ?? 'Login failed';
      print('❌ [BLOC] Login failed - Error: $error');
      emit(AuthError(error));
      print('❌ [BLOC] Emitted AuthError state');
    }
  }

  Future<void> _onAuthRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authService.register(
      username: event.username,
      email: event.email,
      password: event.password,
      passwordConfirm: event.passwordConfirm,
    );

    if (result['success'] == true) {
      emit(AuthAuthenticated(result['user'] as UserModel));
    } else {
      emit(AuthError(result['error']?.toString() ?? 'Registration failed'));
    }
  }

  Future<void> _onAuthLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authService.logout();
    emit(AuthUnauthenticated());
  }

  Future<void> _onAuthSendOtpRequested(
    AuthSendOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    final result = await _authService.sendOtp(event.email);
    
    if (result['success'] == true) {
      emit(AuthOtpSent(event.email));
    } else {
      emit(AuthError(result['error']?.toString() ?? 'Failed to send OTP'));
    }
  }

  Future<void> _onAuthVerifyOtpRequested(
    AuthVerifyOtpRequested event,
    Emitter<AuthState> emit,
  ) async {
     emit(AuthLoading());
     final result = await _authService.verifyOtp(event.email, event.otp);
     
     if (result['success'] == true) {
       emit(AuthAuthenticated(result['user'] as UserModel));
     } else {
       emit(AuthError(result['error']?.toString() ?? 'Invalid OTP'));
       // Re-emit OTP sent state so user can try again without re-entering email
       emit(AuthOtpSent(event.email));
     }
  }
}

