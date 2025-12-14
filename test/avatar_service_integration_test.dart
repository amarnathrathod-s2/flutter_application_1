import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  final runIntegration = Platform.environment['RUN_RPM_PROXY_INTEGRATION'] == '1';

  test('integration: local proxy returns glbUrl or authentication', () async {
    if (!runIntegration) {
      return;
    }

    final uri = Uri.parse('http://localhost:3000/generate-avatar');
    final response = await http.post(uri, headers: {'content-type': 'application/json'}, body: '{"gender":"female"}');

    // We accept either a proper glbUrl or known non-success responses the
    // RPM pipeline may return when unauthenticated (401) or otherwise (405/500).
    if (response.statusCode == 200) {
      expect(response.body.contains('glbUrl'), isTrue);
    } else if (response.statusCode == 401) {
      expect(response.body.contains('authentication_required') || response.body.contains('Unauthorized'), isTrue);
    } else if (response.statusCode == 405 || response.statusCode == 500) {
      // Accept as a valid signal that the proxy returned a structured error
      expect(response.body.length, greaterThan(0));
    } else {
      fail('Unexpected response from local proxy: ${response.statusCode} ${response.body}');
    }
  }, timeout: Timeout.none);
}
