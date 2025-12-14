import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_application_1/services/avatar_service.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generateAvatar saves url to SharedPreferences', () async {
    SharedPreferences.setMockInitialValues({});

    final profile = {'firstName': 'Alice', 'gender': 'female', 'hairColor': 'blonde'};

    final expected = 'https://example.com/avatar-id.glb';
    final mockClient = MockClient((request) async {
      return http.Response('{"model":"$expected"}', 200, headers: {
        'content-type': 'application/json'
      });
    });

    final result = await AvatarService.generateAvatar(profile, client: mockClient);

    final saved = await AvatarService.loadAvatarUrl();

    expect(result.url, expected);
    expect(result.fallback, isFalse);
    expect(result.reason, isNull);
    expect(saved, result.url);
  });

  test('generateAvatar falls back and saves default when remote returns 401', () async {
    SharedPreferences.setMockInitialValues({});

    final profile = {'firstName': 'Alice', 'gender': 'female'};

    final mockClient = MockClient((request) async {
      return http.Response('Unauthorized', 401);
    });

    final result = await AvatarService.generateAvatar(profile, client: mockClient);

    final saved = await AvatarService.loadAvatarUrl();

    expect(result.fallback, isTrue);
    expect(result.reason, 'authentication_required');
    expect(saved, result.url);
  });

  test('generateAvatar via proxy saves glbUrl field and does not fallback', () async {
    SharedPreferences.setMockInitialValues({});

    final profile = {'firstName': 'Eve', 'gender': 'female'};

    final expected = 'https://example.com/proxy-avatar.glb';
    final mockClient = MockClient((request) async {
      // Ensure the request is made to the proxy endpoint
      expect(request.url.path, '/generate-avatar');
      return http.Response('{"glbUrl":"$expected"}', 200, headers: {
        'content-type': 'application/json'
      });
    });

    final result = await AvatarService.generateAvatar(profile, client: mockClient, proxyUrl: 'http://localhost:3000');

    final saved = await AvatarService.loadAvatarUrl();

    expect(result.url, expected);
    expect(result.fallback, isFalse);
    expect(result.reason, isNull);
    expect(saved, result.url);
  });

  test('generateAvatar via proxy returns authentication_required on 401', () async {
    SharedPreferences.setMockInitialValues({});

    final profile = {'firstName': 'Eve', 'gender': 'female'};

    final mockClient = MockClient((request) async {
      return http.Response('Unauthorized', 401);
    });

    final result = await AvatarService.generateAvatar(profile, client: mockClient, proxyUrl: 'http://localhost:3000');

    final saved = await AvatarService.loadAvatarUrl();

    expect(result.fallback, isTrue);
    expect(result.reason, 'authentication_required');
    expect(saved, result.url);
  });
}
