import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final int status;
  final String message;
  const ApiException(this.status, this.message);
  bool get transient =>
      status == 0 || status == 408 || status == 429 || status >= 500;
  @override
  String toString() => message;
}

class ApiService {
  static final instance = ApiService();
  static const configuredUrl = String.fromEnvironment('API_BASE_URL');
  final String baseUrl;
  final http.Client client;
  final FlutterSecureStorage storage;
  String? _token;
  int _generation = 0;
  void Function()? onUnauthorized;
  ApiService({
    String? baseUrl,
    http.Client? client,
    FlutterSecureStorage? storage,
  }) : baseUrl = (baseUrl ?? configuredUrl).replaceAll(RegExp(r'/+$'), ''),
       client = client ?? http.Client(),
       storage = storage ?? const FlutterSecureStorage();
  bool get hasToken => _token != null;
  bool get configured => baseUrl.isNotEmpty;
  Future<void> setToken(String token) async {
    try {
      await storage.write(key: 'api_token', value: token);
      await storage.write(key: 'api_origin', value: baseUrl);
    } catch (_) {
      try {
        await storage.delete(key: 'api_token');
        await storage.delete(key: 'api_origin');
      } catch (_) {}
      rethrow;
    }
    _generation++;
    _token = token;
  }

  Future<void> restoreToken() async {
    if (await storage.read(key: 'api_origin') == baseUrl) {
      _token = await storage.read(key: 'api_token');
    } else {
      _token = null;
    }
  }

  void clearMemory() {
    _generation++;
    _token = null;
  }

  Future<void> clearToken() async {
    clearMemory();
    await storage.delete(key: 'api_token');
    await storage.delete(key: 'api_origin');
  }

  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
  }) async {
    if (!configured) {
      throw const ApiException(
        0,
        'Configure the PortfolioPH server URL to use online accounts.',
      );
    }
    final origin = Uri.parse(baseUrl);
    if (origin.scheme != 'https' && (kReleaseMode || origin.scheme != 'http')) {
      throw const ApiException(0, 'A secure HTTPS server URL is required.');
    }
    final epoch = _generation;
    final req = http.Request(
      method,
      Uri.parse('${baseUrl.replaceAll(RegExp(r'/+$'), '')}/api/v1/$path'),
    );
    req.headers.addAll({
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    });
    if (authenticated) {
      if (_token == null) {
        throw const ApiException(401, 'Please sign in to synchronize.');
      }
      req.headers['Authorization'] = 'Bearer $_token';
    }
    if (body != null) {
      req.body = jsonEncode(body);
    }
    http.Response response;
    try {
      response = await http.Response.fromStream(
        await client.send(req).timeout(const Duration(seconds: 20)),
      ).timeout(const Duration(seconds: 20));
    } on TimeoutException {
      throw const ApiException(
        0,
        'Connection timed out. Your changes remain on this device.',
      );
    } on http.ClientException {
      throw const ApiException(
        0,
        'Server unavailable. Your changes remain on this device.',
      );
    }
    if (authenticated && epoch != _generation) {
      throw const ApiException(401, 'Account changed.');
    }
    Map<String, dynamic> data = {};
    try {
      if (response.body.isNotEmpty) {
        data = jsonDecode(response.body) as Map<String, dynamic>;
      }
    } catch (_) {
      throw ApiException(
        response.statusCode >= 500 ? response.statusCode : 502,
        'The server returned an invalid response.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (authenticated &&
          (response.statusCode == 401 ||
              (response.statusCode == 403 &&
                  data['message'] == 'Account inactive.'))) {
        clearMemory();
        onUnauthorized?.call();
      }
      final message = response.statusCode >= 500
          ? 'The server could not complete this request.'
          : data['message'] as String? ?? 'Request could not be completed.';
      throw ApiException(response.statusCode, message);
    }
    return data;
  }
}
