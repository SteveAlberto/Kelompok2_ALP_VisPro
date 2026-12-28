import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:c_metric/data/services/storage_service.dart';
import 'package:c_metric/domain/rules/messages.dart';
import 'package:http/http.dart' as http;

class ApiResponse {
  final int statusCode;
  final Map<String, dynamic> body;
  final bool isSuccess;
  final bool isUnauthorized;
  final String errorMessage;

  const ApiResponse({
    required this.statusCode,
    required this.body,
    required this.isSuccess,
    this.isUnauthorized = false,
    this.errorMessage = '',
  });
}

class ApiClient {
  final String baseUrl;
  final String apiKey;
  final StorageService storageService;
  final http.Client _httpClient;
  final Duration timeout;
  void Function()? onSessionExpired;

  ApiClient({
    required this.baseUrl,
    required this.apiKey,
    required this.storageService,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
    this.onSessionExpired,
  }) : _httpClient = httpClient ?? http.Client();

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final cleanBase = baseUrl.endsWith('/') ? baseUrl : '$baseUrl/';
    final trimmedPath = path.startsWith('/') ? path.substring(1) : path;
    final cleanPath = trimmedPath.endsWith('/') ? trimmedPath : '$trimmedPath/';
    final uri = Uri.parse('$cleanBase$cleanPath');
    if (queryParameters == null || queryParameters.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: queryParameters);
  }

  Future<Map<String, String>> _buildHeaders({
    required bool requiresAuth,
    required bool hasJsonBody,
  }) async {
    final headers = <String, String>{
      'api_key': apiKey,
    };
    if (hasJsonBody) {
      headers['Content-Type'] = 'application/json';
    }
    if (requiresAuth) {
      final authKey = await storageService.loadAuthKey();
      if (authKey != null && authKey.isNotEmpty) {
        headers['auth_key'] = authKey;
      }
    }
    return headers;
  }

  Future<ApiResponse> get(
    String path, {
    Map<String, String>? queryParameters,
    bool requiresAuth = true,
  }) {
    return _send(
      () async => _httpClient.get(
        _buildUri(path, queryParameters),
        headers: await _buildHeaders(
          requiresAuth: requiresAuth,
          hasJsonBody: false,
        ),
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      () async => _httpClient.post(
        _buildUri(path),
        headers: await _buildHeaders(
          requiresAuth: requiresAuth,
          hasJsonBody: body != null,
        ),
        body: body != null ? jsonEncode(body) : null,
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<ApiResponse> patch(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    return _send(
      () async => _httpClient.patch(
        _buildUri(path),
        headers: await _buildHeaders(
          requiresAuth: requiresAuth,
          hasJsonBody: body != null,
        ),
        body: body != null ? jsonEncode(body) : null,
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<ApiResponse> delete(
    String path, {
    bool requiresAuth = true,
  }) {
    return _send(
      () async => _httpClient.delete(
        _buildUri(path),
        headers: await _buildHeaders(
          requiresAuth: requiresAuth,
          hasJsonBody: false,
        ),
      ),
      requiresAuth: requiresAuth,
    );
  }

  Future<ApiResponse> _send(
    Future<http.Response> Function() request, {
    required bool requiresAuth,
  }) async {
    try {
      final response = await request().timeout(timeout);
      Map<String, dynamic> decoded = {};
      if (response.body.isNotEmpty) {
        final rawDecoded = jsonDecode(response.body);
        if (rawDecoded is Map<String, dynamic>) {
          decoded = rawDecoded;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return ApiResponse(
          statusCode: response.statusCode,
          body: decoded,
          isSuccess: true,
        );
      }

      final rawError = decoded['error'] as String?;
      final isInvalidAuth = requiresAuth &&
          response.statusCode == 401 &&
          (rawError == 'Invalid Auth key.' || rawError == null);

      if (isInvalidAuth) {
        await storageService.clearSession();
        onSessionExpired?.call();
      }

      return ApiResponse(
        statusCode: response.statusCode,
        body: decoded,
        isSuccess: false,
        isUnauthorized: isInvalidAuth,
        errorMessage: AppMessages.fromServerError(
          rawError,
          statusCode: response.statusCode,
        ),
      );
    } on TimeoutException {
      return const ApiResponse(
        statusCode: 0,
        body: {},
        isSuccess: false,
        errorMessage: AppMessages.networkError,
      );
    } on SocketException {
      return const ApiResponse(
        statusCode: 0,
        body: {},
        isSuccess: false,
        errorMessage: AppMessages.networkError,
      );
    } on FormatException {
      return const ApiResponse(
        statusCode: 0,
        body: {},
        isSuccess: false,
        errorMessage: AppMessages.serverBusy,
      );
    } catch (_) {
      return const ApiResponse(
        statusCode: 0,
        body: {},
        isSuccess: false,
        errorMessage: AppMessages.genericError,
      );
    }
  }
}
