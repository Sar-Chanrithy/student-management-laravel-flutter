import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';

/// Exception thrown when an API request fails or returns a non-2xx response.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  const ApiException(this.message, {this.statusCode, this.errors});

  /// Returns the first field validation error if available, otherwise [message].
  String get friendlyMessage {
    if (errors != null && errors!.isNotEmpty) {
      final firstValue = errors!.values.first;
      if (firstValue is List && firstValue.isNotEmpty) {
        return firstValue.first.toString();
      }
      return firstValue.toString();
    }
    return message;
  }

  @override
  String toString() => friendlyMessage;
}

/// Reusable HTTP client for communicating with the Laravel REST API.
class ApiService {
  final String baseUrl;
  final http.Client _client;

  ApiService({
    String? baseUrl,
    http.Client? client,
  })  : baseUrl = baseUrl ?? ApiConfig.baseUrl,
        _client = client ?? http.Client();

  Map<String, String> get _headers => const {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _buildUri(String endpoint, [Map<String, String>? queryParams]) {
    final normalized = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final uri = Uri.parse('$baseUrl$normalized');
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    return _send(
      () => _client
          .get(_buildUri(endpoint, queryParams), headers: _headers)
          .timeout(ApiConfig.timeout),
    );
  }

  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _send(
      () => _client
          .post(
            _buildUri(endpoint),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout),
    );
  }

  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    return _send(
      () => _client
          .put(
            _buildUri(endpoint),
            headers: _headers,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.timeout),
    );
  }

  Future<Map<String, dynamic>> delete(String endpoint) async {
    return _send(
      () => _client
          .delete(_buildUri(endpoint), headers: _headers)
          .timeout(ApiConfig.timeout),
    );
  }

  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn();
      return _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        'Cannot connect to server. Please check that the Laravel API is running and API_BASE_URL is correct.',
      );
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check your network connection and try again.',
      );
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    }
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    Map<String, dynamic> decoded = {};
    if (response.body.isNotEmpty) {
      try {
        final jsonBody = jsonDecode(response.body);
        if (jsonBody is Map<String, dynamic>) {
          decoded = jsonBody;
        }
      } catch (_) {
        throw ApiException(
          'Invalid response from server (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    final message = decoded['message']?.toString() ??
        'Request failed with status ${response.statusCode}.';
    final errors = decoded['errors'] is Map<String, dynamic>
        ? decoded['errors'] as Map<String, dynamic>
        : null;

    throw ApiException(
      message,
      statusCode: response.statusCode,
      errors: errors,
    );
  }
}
