import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
}

class ApiClient {
  ApiClient([http.Client? client]) : _client = client ?? http.Client();

  // Longer than the backend's own limit for reading a job post
  static const _timeout = Duration(seconds: 45);

  final http.Client _client;
  String? token;
  void Function()? onSessionExpired;

  Future<dynamic> send(String method, String path, [Object? body]) async {
    final http.Response res;
    try {
      final request = http.Request(method, Uri.parse('$apiUrl$path'));
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (body != null) {
        request.headers['Content-Type'] = 'application/json';
        request.body = jsonEncode(body);
      }
      res = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(_timeout);
    } catch (_) {
      throw const ApiException('Could not reach the server');
    }

    if (res.statusCode == 401 && token != null) {
      onSessionExpired?.call();
      throw const ApiException('Please log in again');
    }
    return _decode(res);
  }

  dynamic _decode(http.Response res) {
    try {
      final data = res.statusCode == 204
          ? null
          : jsonDecode(utf8.decode(res.bodyBytes));
      if (res.statusCode < 400) return data;
      throw ApiException(data['message']);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException('Unexpected response from the server');
    }
  }
}
