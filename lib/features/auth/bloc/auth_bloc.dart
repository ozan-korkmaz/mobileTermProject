import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../core/logger/app_logger.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
    : _authRepository = authRepository,
      super(AuthInitial()) {
    on<AuthCheckRequested>(_onCheckRequested);
    on<AuthLoginRequested>(_onLoginRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthLogoutRequested>(_onLogoutRequested);
    on<AuthProfileUpdateRequested>(_onProfileUpdateRequested);
  }

  Future<void> _onCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (_authRepository.isLoggedIn) {
      final user = await _authRepository.getUserProfile(
        _authRepository.currentUser!.id,
      );
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthUnauthenticated());
      }
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginRequested(
    AuthLoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthError(message: 'Giriş başarısız'));
      }
    } catch (e) {
      AppLogger.authError('Login BLoC hatası: $e');
      emit(AuthError(message: _parseAuthError(e.toString())));
    }
  }

  Future<void> _onRegisterRequested(
    AuthRegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(AuthLoading());
    try {
      final user = await _authRepository.signUp(
        email: event.email,
        password: event.password,
        fullName: event.fullName,
      );
      if (user != null) {
        emit(AuthAuthenticated(user: user));
      } else {
        emit(AuthError(message: 'Kayıt başarısız'));
      }
    } catch (e) {
      AppLogger.authError('Register BLoC hatası: $e');
      emit(AuthError(message: _parseAuthError(e.toString())));
    }
  }

  Future<void> _onLogoutRequested(
    AuthLogoutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut();
    emit(AuthUnauthenticated());
  }

  Future<void> _onProfileUpdateRequested(
    AuthProfileUpdateRequested event,
    Emitter<AuthState> emit,
  ) async {
    if (state is AuthAuthenticated) {
      final currentUser = (state as AuthAuthenticated).user;
      try {
        await _authRepository.updateProfile(
          userId: currentUser.id,
          fullName: event.fullName,
        );
        emit(
          AuthAuthenticated(
            user: currentUser.copyWith(fullName: event.fullName),
          ),
        );
      } catch (e) {
        AppLogger.error('Profil güncelleme hatası: $e', tag: 'AUTH');
      }
    }
  }

  String _parseAuthError(String error) {
    if (error.contains('Invalid login credentials')) {
      return 'E-posta veya şifre hatalı';
    } else if (error.contains('Email not confirmed')) {
      return 'E-posta adresinizi doğrulayın';
    } else if (error.contains('User already registered')) {
      return 'Bu e-posta zaten kayıtlı';
    } else if (error.contains('Password should be at least')) {
      return 'Şifre en az 6 karakter olmalı';
    } else if (error.contains('network')) {
      return 'İnternet bağlantısı yok';
    }
    return 'Bir hata oluştu, tekrar deneyin';
  }
}
