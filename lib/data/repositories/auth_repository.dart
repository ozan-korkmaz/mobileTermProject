import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_model.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? get currentUser => _supabase.auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user == null) return null;
      AppLogger.authEvent('Giriş başarılı: $email');
      return await getUserProfile(response.user!.id);
    } on AuthException catch (e) {
      AppLogger.authError('Giriş hatası: ${e.message}');
      rethrow;
    } catch (e) {
      AppLogger.authError('Beklenmeyen giriş hatası: $e');
      rethrow;
    }
  }

  Future<UserModel?> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    try {
      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': fullName},
      );
      if (response.user == null) return null;
      final userModel = UserModel(
        id: response.user!.id,
        email: email,
        fullName: fullName,
        role: AppConstants.roleUser,
        createdAt: DateTime.now(),
      );
      await _supabase.from(AppConstants.usersTable).insert(userModel.toJson());
      AppLogger.authEvent('Kayıt başarılı: $email');
      return userModel;
    } on AuthException catch (e) {
      AppLogger.authError('Kayıt hatası: ${e.message}');
      rethrow;
    } catch (e) {
      AppLogger.authError('Beklenmeyen kayıt hatası: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      AppLogger.authEvent('Çıkış yapıldı: ${currentUser?.email}');
      await _supabase.auth.signOut();
    } catch (e) {
      AppLogger.authError('Çıkış hatası: $e');
      rethrow;
    }
  }

  Future<UserModel?> getUserProfile(String userId) async {
    try {
      final data = await _supabase
          .from(AppConstants.usersTable)
          .select()
          .eq('id', userId)
          .single();
      return UserModel.fromJson(data);
    } catch (e) {
      AppLogger.error('Profil alınamadı: $e', tag: 'AUTH');
      return null;
    }
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
  }) async {
    try {
      await _supabase
          .from(AppConstants.usersTable)
          .update({'full_name': fullName})
          .eq('id', userId);
      AppLogger.info('Profil güncellendi', tag: 'AUTH');
    } catch (e) {
      AppLogger.error('Profil güncellenemedi: $e', tag: 'AUTH');
      rethrow;
    }
  }

  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;
}
