import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../config/app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({HttpClient? httpClient}) : _http = httpClient ?? HttpClient();

  final HttpClient _http;
  String? _token;

  void setToken(String? token) {
    _token = token;
  }

  String? get token => _token;

  Future<dynamic> get(String path, {Map<String, String>? query}) async {
    final uri = _buildUri(path, query);
    final request = await _http.getUrl(uri);
    return _send(request);
  }

  Future<dynamic> post(String path, {Object? body}) async {
    final uri = _buildUri(path);
    final request = await _http.postUrl(uri);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    return _send(request);
  }

  Future<dynamic> put(String path, {Object? body}) async {
    final uri = _buildUri(path);
    final request = await _http.putUrl(uri);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    return _send(request);
  }

  Future<dynamic> patch(String path, {Object? body}) async {
    final uri = _buildUri(path);
    final request = await _http.patchUrl(uri);
    if (body != null) {
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
    }
    return _send(request);
  }

  Future<void> delete(String path) async {
    final uri = _buildUri(path);
    final request = await _http.deleteUrl(uri);
    await _send(request);
  }

  Uri _buildUri(String path, [Map<String, String>? query]) {
    final base = Uri.parse('${AppConfig.apiBaseUrl}$path');
    if (query == null || query.isEmpty) return base;
    return base.replace(queryParameters: query);
  }

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> _send(HttpClientRequest request) async {
    request.headers.set(HttpHeaders.acceptHeader, 'application/json');
    if (_token != null && _token!.isNotEmpty) {
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $_token');
    }

    try {
      final response = await request.close().timeout(_timeout);
      final raw = await response.transform(utf8.decoder).join().timeout(_timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (raw.isEmpty) return null;
        return jsonDecode(raw);
      }

      String message = 'Request failed (${response.statusCode})';
      if (raw.isNotEmpty) {
        try {
          final decoded = jsonDecode(raw);
          if (decoded is Map<String, dynamic> && decoded['detail'] != null) {
            message = decoded['detail'].toString();
          }
        } catch (_) {}
      }
      throw ApiException(message, statusCode: response.statusCode);
    } on TimeoutException {
      throw ApiException('Request timed out. Please try again.');
    } on SocketException {
      throw ApiException(
        'Cannot reach the Meal Mate server. Make sure FastAPI is running.',
      );
    } on FormatException {
      throw ApiException('Received an invalid response from the server.');
    }
  }
}
