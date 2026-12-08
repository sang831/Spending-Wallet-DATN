// ignore: deprecated_member_use, the tested Flutter page currently uses Material widgets.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_finance_ai/features/auth/data/auth_api.dart';
import 'package:personal_finance_ai/features/auth/presentation/login_page.dart';

void main() {
  testWidgets('login page shows email and password fields', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(api: AuthApi(), onLogin: () async {}),
      ),
    );

    expect(find.text('Tài chính cá nhân'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mật khẩu'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);
  });
}
