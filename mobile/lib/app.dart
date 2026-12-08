// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/data/auth_api.dart';
import 'features/auth/presentation/login_page.dart';
import 'features/home/presentation/home_page.dart';

class PersonalFinanceApp extends StatefulWidget {
  const PersonalFinanceApp({super.key});

  @override
  State<PersonalFinanceApp> createState() => _PersonalFinanceAppState();
}

class _PersonalFinanceAppState extends State<PersonalFinanceApp> {
  final _api = AuthApi();
  Map<String, dynamic>? _user;
  bool _loading = true;
  bool _offlineSession = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    if (!await _api.hasStoredToken()) {
      if (mounted) {
        setState(() {
          _loading = false;
          _offlineSession = false;
        });
      }
      return;
    }
    try {
      _user = await _api.currentUser();
      _offlineSession = false;
    } on AuthApiException catch (error) {
      _offlineSession = error.retryable && await _api.hasStoredToken();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _onLogin() async {
    final user = await _api.currentUser();
    if (mounted) setState(() => _user = user);
  }

  Future<void> _logout() async {
    await _api.clearSession();
    if (mounted) {
      setState(() {
        _user = null;
        _offlineSession = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Tài chính cá nhân',
        theme: AppTheme.light,
        home: _loading
            ? const Scaffold(body: Center(child: CircularProgressIndicator()))
            : _offlineSession
                ? Scaffold(
                    body: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child:
                            Column(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.cloud_off, size: 48),
                          const SizedBox(height: 12),
                          const Text(
                              'Không thể kết nối máy chủ. Phiên đăng nhập vẫn được lưu.'),
                          const SizedBox(height: 12),
                          FilledButton(
                              onPressed: () {
                                setState(() => _loading = true);
                                _restoreSession();
                              },
                              child: const Text('Thử lại')),
                          TextButton(
                              onPressed: _logout,
                              child: const Text('Đăng xuất')),
                        ]),
                      ),
                    ),
                  )
                : _user == null
                    ? LoginPage(api: _api, onLogin: _onLogin)
                    : HomePage(user: _user!, onLogout: _logout),
      );
}
