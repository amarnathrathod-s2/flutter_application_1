import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'avatar_mapper.dart';

/// Result of an avatar generation attempt.
/// `fallback` is true when we couldn't use the external service and
/// a deterministic/default GLB was chosen instead.
class AvatarResult {
  final String url;
  final bool fallback;
  final String? reason;
  const AvatarResult(this.url, {this.fallback = false, this.reason});
}

/// Simple avatar service that "generates" an avatar model URL based on
/// profile fields. In a production app you'd call a backend or ML service
/// to procedurally generate a custom 3D model. For now this maps some
/// profile attributes to a public sample GLB and saves the chosen URL
/// to SharedPreferences under key `user_avatar_url`.
class AvatarService {
  static const String _prefsKey = 'user_avatar_url';
  /// Optional proxy URL (e.g., http://localhost:3000). If set, generation
  /// requests will be sent to `${proxyUrl}/generate-avatar` instead of the
  /// Ready Player Me subdomain. This can be set by the app at startup.
  static String? proxyUrl;

  /// Test hook: if set, this handler will be called instead of performing
  /// real network requests. Useful for integration tests to stub behavior.
  static Future<AvatarResult> Function(dynamic profileData, {http.Client? client, String? proxyUrl})? generateAvatarHandler;

  /// Returns the saved avatar URL (or null)
  static Future<String?> loadAvatarUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefsKey);
  }

  /// Backwards-compatible alias used by some older widgets
  static Future<String?> getSavedAvatarUrl() => loadAvatarUrl();

  /// Clear saved avatar
  static Future<void> clearAvatar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefsKey);
  }

  /// URL of a web-based avatar creator/editor. Widgets like the WebView
  /// avatar creator use this as the editor URL. In production this would
  /// point to a proper avatar editor (e.g. Ready Player Me or a custom one).
  static String createAvatar() {
    return 'https://networking-1i9tqv.readyplayer.me/avatar';
  }

  static Future<void> saveAvatarUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, url);
  }

  /// Generate an avatar from profile data. This returns an [AvatarResult]
  /// containing the GLB model URL and whether a fallback was used.
  /// The method will POST to the Ready Player Me subdomain and attempt
  /// to extract a .glb URL from the response. If the request fails
  /// (auth required or other error) we deterministically choose a
  /// fallback GLB so the app always has something to display.
  static Future<AvatarResult> generateAvatar(dynamic profileData, {http.Client? client, String? proxyUrl}) async {
    // If a test override is provided, use it for deterministic tests.
    if (generateAvatarHandler != null) {
      return await generateAvatarHandler!(profileData, client: client, proxyUrl: proxyUrl);
    }
    // This method expects an AvatarParams object or a map that we can map
    // to AvatarParams. It will POST to the Ready Player Me subdomain and
    // attempt to extract a .glb URL from the response.

    AvatarParams params;
    if (profileData is AvatarParams) {
      params = profileData;
    } else {
      params = AvatarMapper.mapFromProfile(profileData);
    }

    // If a proxy URL is configured either via the named parameter or the
    // static `AvatarService.proxyUrl`, prefer sending the request to the
    // proxy endpoint which is expected to expose a `/generate-avatar` POST
    // endpoint that returns `{ glbUrl: 'https://...' }` on success.
    final effectiveProxy = proxyUrl ?? AvatarService.proxyUrl;
    final Uri uri;
    final bool usingProxy = effectiveProxy != null && effectiveProxy.isNotEmpty;
    if (usingProxy) {
      final base = effectiveProxy!.endsWith('/') ? effectiveProxy.substring(0, effectiveProxy.length - 1) : effectiveProxy;
      uri = Uri.parse('$base/generate-avatar');
    } else {
      uri = Uri.parse('https://networking-1i9tqv.readyplayer.me/avatar');
    }
    client ??= http.Client();

    final response = await client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(params.toJson()),
    );

    // If using a proxy, we expect a JSON response with a `glbUrl` field.
    if (usingProxy) {
      if (response.statusCode == 401 || response.statusCode == 403) {
        final fallback = selectFallbackGlb(params);
        await saveAvatarUrl(fallback);
        return AvatarResult(fallback, fallback: true, reason: 'authentication_required');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final fallback = selectFallbackGlb(params);
        await saveAvatarUrl(fallback);
        return AvatarResult(fallback, fallback: true, reason: 'status_${response.statusCode}');
      }

      dynamic decoded;
      try {
        decoded = jsonDecode(response.body);
      } catch (_) {
        decoded = null;
      }

      String? glb = decoded is Map && decoded['glbUrl'] is String ? decoded['glbUrl'] as String : null;
      if (glb == null || glb.isEmpty) {
        final fallback = selectFallbackGlb(params);
        await saveAvatarUrl(fallback);
        return AvatarResult(fallback, fallback: true, reason: 'no_glb_in_response');
      }

      await saveAvatarUrl(glb);
      return AvatarResult(glb, fallback: false);
    }

    // Non-proxy behavior: attempt to find a .glb URL anywhere in the response
    // (some pipeline responses embed the link in nested objects or raw text).
    if (response.statusCode == 401 || response.statusCode == 403) {
      final fallback = selectFallbackGlb(params);
      await saveAvatarUrl(fallback);
      return AvatarResult(fallback, fallback: true, reason: 'authentication_required');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final fallback = selectFallbackGlb(params);
      await saveAvatarUrl(fallback);
      return AvatarResult(fallback, fallback: true, reason: 'status_${response.statusCode}');
    }

    final body = response.body;
    dynamic decoded;
    try {
      decoded = jsonDecode(body);
    } catch (_) {
      decoded = null;
    }

    // Try to find a .glb url anywhere in the response object or raw body
    String? glbUrl = _findGlbUrl(decoded) ?? _findGlbUrl(body);
    if (glbUrl == null) {
      final fallback = selectFallbackGlb(params);
      await saveAvatarUrl(fallback);
      return AvatarResult(fallback, fallback: true, reason: 'no_glb_in_response');
    }

    await saveAvatarUrl(glbUrl);
    return AvatarResult(glbUrl, fallback: false);
  }

  static String selectFallbackGlb(AvatarParams params) {
    // Deterministic fallback selection based on simple profile attributes
    // so that users still get a 3D avatar even when the external service
    // is not available or requires login.
    // These are stable public sample models.
    const male = 'https://modelviewer.dev/shared-assets/models/RobotExpressive.glb';
    const female = 'https://modelviewer.dev/shared-assets/models/Astronaut.glb';
    const other = 'https://cdn.jsdelivr.net/gh/KhronosGroup/glTF-Sample-Models@master/2.0/Avocado/glTF-Binary/Avocado.glb';

    final gender = (params.gender ?? '').toLowerCase();
    if (gender.contains('male')) return male;
    if (gender.contains('female')) return female;
    return other;
  }

  static String? _findGlbUrl(dynamic data) {
    if (data == null) return null;
    if (data is String) {
      final regex = RegExp(r'https?://\S+\.glb');
      final match = regex.firstMatch(data.replaceAll('\'', ''));
      return match?.group(0);
    }
    if (data is Map) {
      for (final v in data.values) {
        final found = _findGlbUrl(v);
        if (found != null) return found;
      }
    }
    if (data is List) {
      for (final v in data) {
        final found = _findGlbUrl(v);
        if (found != null) return found;
      }
    }
    return null;
  }
}
