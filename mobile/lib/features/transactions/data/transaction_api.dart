import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../core/config/api_config.dart';

class TransactionApi {
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'access_token';
  final http.Client _client = http.Client();
  Uri _uri(String path, [Map<String, String>? query]) => Uri.parse(
          '${ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), '')}/api/v1$path')
      .replace(queryParameters: query);

  Future<Map<String, String>> _headers() async {
    final token = await _storage.read(key: _tokenKey);
    if (token == null) throw Exception('Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.');
    return {'Authorization': 'Bearer $token', 'Content-Type': 'application/json'};
  }

  Future<dynamic> _check(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isEmpty ? null : jsonDecode(response.body);
    }
    try {
      final body = jsonDecode(response.body);
      throw Exception(body['detail']?.toString() ?? 'Yêu cầu thất bại (${response.statusCode}).');
    } on FormatException {
      throw Exception('Yêu cầu thất bại (${response.statusCode}).');
    }
  }

  Future<List<Map<String, dynamic>>> categories(String type) async {
    final response = await _client.get(_uri('/categories', {'type': type}), headers: await _headers());
    return (await _check(response) as List).cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> list({DateTime? from, DateTime? to, String? categoryId}) async {
    final query = <String, String>{};
    if (from != null) query['from'] = _date(from);
    if (to != null) query['to'] = _date(to);
    if (categoryId != null) query['category_id'] = categoryId;
    final response = await _client.get(_uri('/transactions', query), headers: await _headers());
    return (await _check(response) as List).cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> save(Map<String, dynamic> data, {String? id}) async {
    final response = id == null
        ? await _client.post(_uri('/transactions'), headers: await _headers(), body: jsonEncode(data))
        : await _client.patch(_uri('/transactions/$id'), headers: await _headers(), body: jsonEncode(data));
    return (await _check(response)) as Map<String, dynamic>;
  }

  Future<void> delete(String id) async {
    await _check(await _client.delete(_uri('/transactions/$id'), headers: await _headers()));
  }

  static String _date(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
