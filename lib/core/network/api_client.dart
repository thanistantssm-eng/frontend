import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import 'api_exception.dart';

typedef TokenProvider = Future<String?> Function();
typedef UnauthorizedHandler = Future<void> Function();

class ApiClient {
  ApiClient({
    required this.tokenProvider,
    this.onUnauthorized,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final TokenProvider tokenProvider;
  final UnauthorizedHandler? onUnauthorized;
  final http.Client _client;

  Future<dynamic> get(String path, {Map<String, String>? query}) =>
      request('GET', path, query: query);

  Future<dynamic> post(String path, {Object? body}) =>
      request('POST', path, body: body);

  Future<dynamic> put(String path, {Object? body}) =>
      request('PUT', path, body: body);

  Future<dynamic> patch(String path, {Object? body}) =>
      request('PATCH', path, body: body);

  Future<dynamic> delete(String path, {Object? body}) =>
      request('DELETE', path, body: body);

  Future<dynamic> request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
  }) async {
    if (!AppConfig.hasApiBaseUrl) {
      throw ApiException(
        code: 'API_BASE_URL_MISSING',
        message: 'API_BASE_URL is not configured for this build.',
        statusCode: 0,
      );
    }

    var uri = Uri.parse(AppConfig.endpoint(path));
    if (query != null && query.isNotEmpty) {
      uri = uri.replace(queryParameters: {...uri.queryParameters, ...query});
    }

    final headers = <String, String>{
      'Accept': 'application/json',
      'X-Request-Id': _requestId(),
    };

    final token = await tokenProvider();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    if (body != null) headers['Content-Type'] = 'application/json';

    late http.Response response;
    try {
      switch (method) {
        case 'GET':
          response = await _client.get(uri, headers: headers);
          break;
        case 'POST':
          response = await _client.post(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;
        case 'PUT':
          response = await _client.put(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;
        case 'PATCH':
          response = await _client.patch(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;
        case 'DELETE':
          response = await _client.delete(
            uri,
            headers: headers,
            body: body == null ? null : jsonEncode(body),
          );
          break;
        default:
          throw ArgumentError('Unsupported method $method');
      }
    } on http.ClientException catch (e) {
      throw ApiException(
        code: 'NETWORK_ERROR',
        message: 'Could not reach the WhileAway server.',
        statusCode: 0,
        details: e.message,
      );
    }

    final decoded = _decode(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
        return decoded['data'];
      }
      return decoded;
    }

    if (response.statusCode == 401 && onUnauthorized != null) {
      await onUnauthorized!();
    }

    if (decoded is Map<String, dynamic> && decoded['error'] is Map) {
      final error = Map<String, dynamic>.from(decoded['error'] as Map);
      throw ApiException(
        code: '${error['code'] ?? 'HTTP_${response.statusCode}'}',
        message: '${error['message'] ?? 'Request failed.'}',
        statusCode: response.statusCode,
        details: error['details'],
        requestId: error['requestId']?.toString(),
      );
    }

    throw ApiException(
      code: 'HTTP_${response.statusCode}',
      message: response.reasonPhrase ?? 'Request failed.',
      statusCode: response.statusCode,
      details: decoded,
    );
  }

  Future<http.Response> putSignedBytes({
    required String url,
    required Uint8List bytes,
    Map<String, String>? headers,
  }) async {
    final response = await _client.put(
      Uri.parse(url),
      headers: headers ?? const {},
      body: bytes,
    );
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        code: 'SIGNED_UPLOAD_FAILED',
        message: 'Media upload failed.',
        statusCode: response.statusCode,
        details: response.body,
      );
    }
    return response;
  }

  Future<Uint8List> downloadBytes(String path) async {
    if (!AppConfig.hasApiBaseUrl) {
      throw ApiException(
        code: 'API_BASE_URL_MISSING',
        message: 'API_BASE_URL is not configured for this build.',
        statusCode: 0,
      );
    }
    final token = await tokenProvider();
    final response = await _client.get(
      Uri.parse(AppConfig.endpoint(path)),
      headers: {
        'Accept': '*/*',
        'X-Request-Id': _requestId(),
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode == 401 && onUnauthorized != null) {
      await onUnauthorized!();
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        code: 'DOWNLOAD_FAILED',
        message: 'Export download failed.',
        statusCode: response.statusCode,
      );
    }
    return response.bodyBytes;
  }

  dynamic _decode(String body) {
    if (body.trim().isEmpty) return <String, dynamic>{};
    try {
      return jsonDecode(body);
    } catch (_) {
      return body;
    }
  }

  String _requestId() {
    final random = Random.secure().nextInt(1 << 32).toRadixString(16);
    return 'wa_${DateTime.now().microsecondsSinceEpoch}_$random';
  }

  void close() => _client.close();
}
