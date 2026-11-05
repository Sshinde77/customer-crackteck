import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Logs every HTTP request, response, and transport error in debug builds.
///
/// Sensitive values are masked before printing. The response stream is rebuilt
/// after logging so callers can consume it normally.
class ApiLoggingClient extends http.BaseClient {
  ApiLoggingClient(this._inner);

  final http.Client _inner;

  static const Set<String> _sensitiveKeys = {
    'authorization',
    'access_token',
    'accesstoken',
    'refresh_token',
    'refreshtoken',
    'token',
    'password',
    'password_confirmation',
    'otp',
    'pin',
    'secret',
    'api_key',
    'apikey',
  };

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (!kDebugMode) return _inner.send(request);

    final requestId = DateTime.now().microsecondsSinceEpoch.toString();
    final stopwatch = Stopwatch()..start();

    _log('[$requestId] API REQUEST');
    _log('[$requestId] ${request.method} ${_safeUri(request.url)}');
    _log('[$requestId] Headers: ${_safeHeaders(request.headers)}');
    _logRequestPayload(requestId, request);

    try {
      final streamedResponse = await _inner.send(request);
      final responseBytes = await streamedResponse.stream.toBytes();
      stopwatch.stop();

      _log('[$requestId] API RESPONSE (${stopwatch.elapsedMilliseconds} ms)');
      final statusText =
          '${streamedResponse.statusCode} ${streamedResponse.reasonPhrase ?? ''}'
              .trimRight();
      _log('[$requestId] Status: $statusText');
      _log('[$requestId] Headers: ${_safeHeaders(streamedResponse.headers)}');
      _log('[$requestId] Body: ${_safeBody(utf8.decode(responseBytes, allowMalformed: true))}');

      return http.StreamedResponse(
        Stream<List<int>>.value(responseBytes),
        streamedResponse.statusCode,
        contentLength: responseBytes.length,
        request: streamedResponse.request,
        headers: streamedResponse.headers,
        isRedirect: streamedResponse.isRedirect,
        persistentConnection: streamedResponse.persistentConnection,
        reasonPhrase: streamedResponse.reasonPhrase,
      );
    } catch (error, stackTrace) {
      stopwatch.stop();
      _log('[$requestId] API ERROR (${stopwatch.elapsedMilliseconds} ms)');
      _log('[$requestId] ${error.runtimeType}: $error');
      _log('[$requestId] Stack trace: $stackTrace');
      rethrow;
    }
  }

  void _logRequestPayload(String requestId, http.BaseRequest request) {
    if (request is http.Request) {
      _log('[$requestId] Body: ${_safeBody(request.body)}');
      return;
    }
    if (request is http.MultipartRequest) {
      _log('[$requestId] Fields: ${_redactMap(request.fields)}');
      final files = request.files
          .map((file) => {
                'field': file.field,
                'filename': file.filename,
                'length': file.length,
                'contentType': file.contentType.toString(),
              })
          .toList();
      _log('[$requestId] Files: $files');
      return;
    }
    _log('[$requestId] Body: <streamed request body>');
  }

  Uri _safeUri(Uri uri) {
    if (uri.queryParameters.isEmpty) return uri;
    return uri.replace(queryParameters: _redactMap(uri.queryParameters));
  }

  Map<String, String> _safeHeaders(Map<String, String> headers) =>
      _redactMap(headers);

  Map<String, String> _redactMap(Map<String, String> values) {
    return values.map(
      (key, value) => MapEntry(key, _isSensitive(key) ? '<redacted>' : value),
    );
  }

  String _safeBody(String body) {
    if (body.isEmpty) return '<empty>';
    try {
      return const JsonEncoder.withIndent('  ').convert(
        _redactJson(jsonDecode(body)),
      );
    } catch (_) {
      return body;
    }
  }

  dynamic _redactJson(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, nestedValue) => MapEntry(
          key,
          _isSensitive(key.toString()) ? '<redacted>' : _redactJson(nestedValue),
        ),
      );
    }
    if (value is List) return value.map(_redactJson).toList();
    return value;
  }

  bool _isSensitive(String key) {
    final normalized = key.toLowerCase().replaceAll('-', '_').trim();
    return _sensitiveKeys.contains(normalized) ||
        normalized.contains('password') ||
        normalized.contains('token') ||
        normalized.contains('secret');
  }

  void _log(String message) {
    const chunkSize = 800;
    for (var start = 0; start < message.length; start += chunkSize) {
      final end = (start + chunkSize < message.length)
          ? start + chunkSize
          : message.length;
      debugPrint(message.substring(start, end));
    }
  }

  @override
  void close() => _inner.close();
}
