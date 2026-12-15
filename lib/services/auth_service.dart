import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  static const _clientId = 'b1a00492-073a-47ea-816f-4c329264a828';
  static const _deviceCodeUrl = 'https://auth.x.ai/oauth2/device/code';
  static const _tokenUrl = 'https://auth.x.ai/oauth2/token';
  static const _scopes = 'openid profile email offline_access grok-cli:access api:access';

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    return token != null && token.isNotEmpty;
  }

  Future<Map<String, dynamic>> startDeviceLogin() async {
    final response = await http.post(
      Uri.parse(_deviceCodeUrl),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: {
        'client_id': _clientId,
        'scope': _scopes,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('请求设备码失败: ${response.body}');
    }

    return jsonDecode(response.body);
  }

  Future<bool> pollForToken(String deviceCode, int interval) async {
    final prefs = await SharedPreferences.getInstance();
    while (true) {
      await Future.delayed(Duration(seconds: interval));
      final response = await http.post(
        Uri.parse(_tokenUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
          'device_code': deviceCode,
          'client_id': _clientId,
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await prefs.setString('access_token', data['access_token'] ?? '');
        await prefs.setString('refresh_token', data['refresh_token'] ?? '');
        return true;
      }

      final body = response.body;
      if (body.contains('authorization_pending')) continue;
      if (body.contains('slow_down')) {
        await Future.delayed(const Duration(seconds: 5));
        continue;
      }
      if (body.contains('expired_token') || body.contains('access_denied')) {
        return false;
      }
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
  }
}
