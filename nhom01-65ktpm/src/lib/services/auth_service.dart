import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../main.dart';

/// Dịch vụ quản lý toàn bộ các tác vụ Xác thực (Authentication) với Supabase
class AuthService {
  final SupabaseClient _client;

  AuthService({SupabaseClient? client}) : _client = client ?? supabase;

  /// Xác định Redirect URL chuẩn theo nền tảng:
  /// - Web: dùng đúng origin hiện tại (ví dụ http://localhost:54321) để hỗ trợ mọi cổng
  /// - Mobile: dùng deep link `io.supabase.baller://login-callback`
  static String? resolveOAuthRedirectUrl({
    required bool isWeb,
    required Uri baseUri,
  }) {
    if (isWeb) {
      final isHttp = baseUri.scheme == 'http' || baseUri.scheme == 'https';
      if (isHttp && baseUri.hasAuthority && baseUri.origin.isNotEmpty) {
        return baseUri.origin;
      }
      return null;
    }
    return 'io.supabase.baller://login-callback';
  }

  /// Lấy redirect URL mặc định phù hợp cho cả Mobile (Deep link) và Web
  String? get _defaultRedirectUrl => resolveOAuthRedirectUrl(
        isWeb: kIsWeb,
        baseUri: Uri.base,
      );

  /// Lấy LaunchMode phù hợp cho từng nền tảng
  LaunchMode get _defaultLaunchMode =>
      kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication;

  /// Lấy thông tin người dùng / cầu thủ hiện đang đăng nhập
  User? get currentUser => _client.auth.currentUser;

  /// Lấy User ID dạng UUID của người dùng hiện tại
  String? get currentUserId => _client.auth.currentUser?.id;

  /// Kiểm tra xem người dùng đã đăng nhập hay chưa
  bool get isAuthenticated => currentUser != null;

  /// Lắng nghe luồng thay đổi trạng thái đăng nhập / đăng xuất
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  /// 1. Đăng nhập bằng Email và Mật khẩu
  Future<AuthResponse> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email.trim(),
        password: password.trim(),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// 2. Đăng ký tài khoản cầu thủ mới kèm Metadata (Họ tên, Vị trí, Chân thuận)
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String position = 'Tiền đạo',
    String preferredFoot = 'Chân phải',
  }) async {
    try {
      final response = await _client.auth.signUp(
        email: email.trim(),
        password: password.trim(),
        data: {
          'full_name': fullName.trim(),
          'position': position,
          'preferred_foot': preferredFoot,
        },
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// 3. Gửi yêu cầu đặt lại mật khẩu qua Email (Quên mật khẩu)
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _client.auth.resetPasswordForEmail(email.trim());
    } catch (e) {
      rethrow;
    }
  }

  /// 4. Đổi mật khẩu mới cho người dùng đang đăng nhập
  Future<UserResponse> updatePassword({required String newPassword}) async {
    try {
      final response = await _client.auth.updateUser(
        UserAttributes(password: newPassword.trim()),
      );
      return response;
    } catch (e) {
      rethrow;
    }
  }

  /// 5. Đăng xuất khỏi hệ thống
  Future<void> signOut() async {
    try {
      await _client.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }

  /// 6. Đăng nhập bằng Google OAuth
  Future<bool> signInWithGoogle({String? redirectTo}) async {
    try {
      return await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: redirectTo ?? _defaultRedirectUrl,
        authScreenLaunchMode: _defaultLaunchMode,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// 7. Đăng nhập bằng Apple OAuth
  Future<bool> signInWithApple({String? redirectTo}) async {
    try {
      return await _client.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: redirectTo ?? _defaultRedirectUrl,
        authScreenLaunchMode: _defaultLaunchMode,
      );
    } catch (e) {
      rethrow;
    }
  }

  /// 8. Đăng nhập bằng GitHub OAuth
  Future<bool> signInWithGithub({String? redirectTo}) async {
    try {
      return await _client.auth.signInWithOAuth(
        OAuthProvider.github,
        redirectTo: redirectTo ?? _defaultRedirectUrl,
        authScreenLaunchMode: _defaultLaunchMode,
      );
    } catch (e) {
      rethrow;
    }
  }
}
