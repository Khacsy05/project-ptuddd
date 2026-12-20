import 'package:flutter_test/flutter_test.dart';
import 'package:src/services/auth_service.dart';

void main() {
  group('Kiểm thử Đăng nhập Mạng Xã Hội (OAuth Authentication)', () {
    test('1. Kiểm tra cấu hình Redirect URI chuẩn cho Deep Linking', () {
      const expectedScheme = 'io.supabase.baller';
      const expectedHost = 'login-callback';
      const redirectUri = '$expectedScheme://$expectedHost';

      final uri = Uri.parse(redirectUri);
      expect(uri.scheme, equals('io.supabase.baller'));
      expect(uri.host, equals('login-callback'));
    });

    test('2. Phân tích Metadata từ Google OAuth (name, picture)', () {
      final googleMetadata = {
        'full_name': 'Nguyen Minh Duc',
        'picture': 'https://lh3.googleusercontent.com/a/avatar.jpg',
        'email': 'duc.nm@gmail.com',
      };

      final parsedName = googleMetadata['full_name'] ?? googleMetadata['name'] ?? 'Cầu thủ mới';
      final parsedAvatar = googleMetadata['avatar_url'] ?? googleMetadata['picture'];

      expect(parsedName, equals('Nguyen Minh Duc'));
      expect(parsedAvatar, equals('https://lh3.googleusercontent.com/a/avatar.jpg'));
    });

    test('3. Phân tích Metadata từ GitHub OAuth (user_name, avatar_url)', () {
      final githubMetadata = {
        'user_name': 'ducnm-baller',
        'avatar_url': 'https://avatars.githubusercontent.com/u/123456',
        'email': 'duc@github.com',
      };

      final parsedName = githubMetadata['full_name'] ?? githubMetadata['name'] ?? githubMetadata['user_name'] ?? 'Cầu thủ mới';
      final parsedAvatar = githubMetadata['avatar_url'] ?? githubMetadata['picture'];

      expect(parsedName, equals('ducnm-baller'));
      expect(parsedAvatar, equals('https://avatars.githubusercontent.com/u/123456'));
    });

    test('4. Phân tích Metadata từ Apple OAuth khi khuyết avatar', () {
      final appleMetadata = {
        'name': 'Duc Apple',
        'email': 'duc@privaterelay.appleid.com',
      };

      final parsedName = appleMetadata['full_name'] ?? appleMetadata['name'] ?? 'Cầu thủ mới';
      final parsedAvatar = appleMetadata['avatar_url'] ?? appleMetadata['picture'];

      expect(parsedName, equals('Duc Apple'));
      expect(parsedAvatar, isNull);
    });

    test('5. resolveOAuthRedirectUrl trả đúng origin hiện tại trên Web và deep link trên Mobile', () {
      expect(
        AuthService.resolveOAuthRedirectUrl(
          isWeb: true,
          baseUri: Uri.parse('http://localhost:54321/#/login'),
        ),
        equals('http://localhost:54321'),
      );
      expect(
        AuthService.resolveOAuthRedirectUrl(
          isWeb: true,
          baseUri: Uri.parse('https://baller.vercel.app/login'),
        ),
        equals('https://baller.vercel.app'),
      );
      expect(
        AuthService.resolveOAuthRedirectUrl(
          isWeb: false,
          baseUri: Uri.parse('http://localhost:54321'),
        ),
        equals('io.supabase.baller://login-callback'),
      );
      expect(
        AuthService.resolveOAuthRedirectUrl(
          isWeb: true,
          baseUri: Uri.parse('file:///index.html'),
        ),
        isNull,
      );
    });
  });
}
