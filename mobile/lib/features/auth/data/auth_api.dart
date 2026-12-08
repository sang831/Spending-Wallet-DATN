import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.message, {this.retryable = false});
  final String message;
  final bool retryable;
  @override
  String toString() => message;
}

class AuthApi {
  static const _tokenKey = 'access_token';
  static const _storage = FlutterSecureStorage();
  final http.Client _client = http.Client();

  Uri _uri(String path) => Uri.parse(
      '${ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/v1$path');

  Future<bool> hasStoredToken() async =>
      (await _storage.read(key: _tokenKey)) != null;

  Future<void> login(String email, String password) async {
    try {
      final response = await _client
          .post(_uri('/auth/login'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'email': email.trim(), 'password': password}))
          .timeout(const Duration(seconds: 15));
      final body = _decode(response);
      if (response.statusCode != 200) throw AuthApiException(_message(body));
      final token = body['access_token'];
      if (token is! String || token.isEmpty) {
        throw const AuthApiException('Phản hồi đăng nhập không hợp lệ.');
      }
      await _storage.write(key: _tokenKey, value: token);
    } on AuthApiException {
      rethrow;
    } catch (_) {
      throw const AuthApiException(
          'Không thể kết nối máy chủ. Kiểm tra mạng và địa chỉ API.',
          retryable: true);
    }
  }

  Future<Map<String, dynamic>> currentUser() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) throw const AuthApiException('Chưa đăng nhập.');
    try {
      final response = await _client.get(_uri('/auth/me'), headers: {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
      }).timeout(const Duration(seconds: 15));
      final body = _decode(response);
      if (response.statusCode != 200) {
        if (response.statusCode == 401) await clearSession();
        throw AuthApiException(_message(body));
      }
      return body;
    } on AuthApiException {
      rethrow;
    } catch (_) {
      throw const AuthApiException(
          'Không thể kết nối máy chủ. Kiểm tra mạng và địa chỉ API.',
          retryable: true);
    }
  }

  Future<void> clearSession() => _storage.delete(key: _tokenKey);

  Map<String, dynamic> _decode(http.Response response) {
    try {
      final value = jsonDecode(response.body);
      return value is Map<String, dynamic> ? value : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  String _message(Map<String, dynamic> body) {
    final detail = body['detail'];
    if (detail is String) return detail;
    if (detail is List) {
      final messages = detail
          .whereType<Map<String, dynamic>>()
          .map((item) => item['msg'])
          .whereType<String>()
          .toList();
      if (messages.isNotEmpty) return messages.join(' ');
    }
    return 'Yêu cầu thất bại. Vui lòng thử lại.';
  }
}
