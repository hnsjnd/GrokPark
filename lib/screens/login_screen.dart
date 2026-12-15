import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _loading = false;
  String? _userCode;
  String? _status;

  Future<void> _startLogin() async {
    setState(() {
      _loading = true;
      _status = '正在请求登录...';
    });

    try {
      final data = await AuthService.instance.startDeviceLogin();
      final userCode = data['user_code'] as String? ?? '';
      final verificationUri = data['verification_uri'] as String? ?? 'https://accounts.x.ai';
      final interval = data['interval'] as int? ?? 5;
      final deviceCode = data['device_code'] as String? ?? '';

      setState(() {
        _userCode = userCode;
        _status = '请在浏览器中完成授权';
      });

      final uri = Uri.parse(verificationUri);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }

      final success = await AuthService.instance.pollForToken(deviceCode, interval);
      if (success && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      } else {
        setState(() => _status = '登录失败或已取消');
      }
    } catch (e) {
      setState(() => _status = '错误: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'GrokPark',
                style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '用 Grok 账号登录 · 抖音式浏览',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 48),
              if (_userCode != null) ...[
                const Text('你的授权码：', style: TextStyle(fontSize: 16)),
                const SizedBox(height: 8),
                SelectableText(
                  _userCode!,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 4),
                ),
                const SizedBox(height: 16),
                Text(_status ?? '', textAlign: TextAlign.center),
              ] else ...[
                FilledButton(
                  onPressed: _loading ? null : _startLogin,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    backgroundColor: const Color(0xFFFF2D55),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('用 Grok 账号登录', style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(height: 16),
                const Text(
                  '点击后会打开浏览器完成授权\n与 Mika 使用相同的设备码流程',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
