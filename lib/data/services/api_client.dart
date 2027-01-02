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
  String? _lastExpiredAuthKey;

  ApiClient({
    required this.baseUrl,
    required this.apiKey,
    required this.storageService,
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 20),
    this.onSessionExpired,
  }) : _httpClient = httpClient ?? http.Client();

  String _normalizePath(String path) {
    final parsedInput = Uri.parse(path);
    final rawPath = parsedInput.path.replaceAll(RegExp(r'^/+|/+$'), '');
    if (rawPath.isEmpty) {
      return '';
    }
    return '$rawPath/';
  }

  Uri _buildUri(String path, [Map<String, String>? queryParameters]) {
    final cleanBase = baseUrl.replaceAll(RegExp(r'/+$'), '');
    final parsedInput = Uri.parse(path);
    final normalizedPath = _normalizePath(path);
    final fullUrl = '$cleanBase/$normalizedPath';
    final uri = Uri.parse(fullUrl);
    final mergedParams = <String, String>{
      ...parsedInput.queryParameters,
      ...?queryParameters,
    };
    if (mergedParams.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: mergedParams);
  }

  Future<Map<String, String>> _buildHeaders({
    required bool requiresAuth,
    required bool isJsonMethod,
  }) async {
    final headers = <String, String>{
      'api_key': apiKey,
    };
    if (isJsonMethod) {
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
    final uri = _buildUri(path, queryParameters);
    return _send(
      (headers) => _httpClient.get(uri, headers: headers),
      requiresAuth: requiresAuth,
      isJsonMethod: false,
      normalizedPath: _normalizePath(path),
    );
  }

  Future<ApiResponse> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    final uri = _buildUri(path);
    return _send(
      (headers) => _httpClient.post(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
      requiresAuth: requiresAuth,
      isJsonMethod: true,
      normalizedPath: _normalizePath(path),
    );
  }

  Future<ApiResponse> patch(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) {
    final uri = _buildUri(path);
    return _send(
      (headers) => _httpClient.patch(
        uri,
        headers: headers,
        body: body != null ? jsonEncode(body) : null,
      ),
      requiresAuth: requiresAuth,
      isJsonMethod: true,
      normalizedPath: _normalizePath(path),
    );
  }

  Future<ApiResponse> delete(
    String path, {
    bool requiresAuth = true,
  }) {
    final uri = _buildUri(path);
    return _send(
      (headers) => _httpClient.delete(uri, headers: headers),
      requiresAuth: requiresAuth,
      isJsonMethod: false,
      normalizedPath: _normalizePath(path),
    );
  }

  Future<ApiResponse> _send(
    Future<http.Response> Function(Map<String, String> headers) request, {
    required bool requiresAuth,
    required bool isJsonMethod,
    required String normalizedPath,
  }) async {
    try {
      final headers = await _buildHeaders(
        requiresAuth: requiresAuth,
        isJsonMethod: isJsonMethod,
      );
      final usedAuthKey = headers['auth_key'];
      if (usedAuthKey != null && usedAuthKey != _lastExpiredAuthKey) {
        _lastExpiredAuthKey = null;
      }

      final response = await request(headers).timeout(timeout);

      Map<String, dynamic> decoded = {};
      bool hasFormatError = false;
      if (response.body.isNotEmpty) {
        try {
          final rawDecoded = jsonDecode(response.body);
          if (rawDecoded is Map<String, dynamic>) {
            decoded = rawDecoded;
          }
        } on FormatException {
          hasFormatError = true;
        }
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        if (hasFormatError) {
          return ApiResponse(
            statusCode: response.statusCode,
            body: const {},
            isSuccess: false,
            errorMessage: AppMessages.serverBusy,
          );
        }
        _lastExpiredAuthKey = null;
        return ApiResponse(
          statusCode: response.statusCode,
          body: decoded,
          isSuccess: true,
        );
      }

      final rawErrorValue = decoded['error'];
      final rawError = rawErrorValue is String
          ? rawErrorValue
          : rawErrorValue?.toString();
      final isApiKeyError =
          rawError == 'Invalid API key.' || rawError == 'API key is missing.';
      final isLoginCredentialError =
          rawError == 'Incorrect email or password.';
      final isInvalidAuth = requiresAuth &&
          response.statusCode == 401 &&
          !isApiKeyError &&
          !isLoginCredentialError;

      if (isInvalidAuth) {
        await storageService.clearSession();
        final isLogoutRequest = normalizedPath == 'api/logout/';
        final alreadyNotified =
            usedAuthKey != null && usedAuthKey == _lastExpiredAuthKey;
        if (!isLogoutRequest && !alreadyNotified) {
          _lastExpiredAuthKey = usedAuthKey;
          onSessionExpired?.call();
        }
      }

      final errorMessage = hasFormatError &&
              response.statusCode != 401 &&
              response.statusCode != 403 &&
              response.statusCode != 429
          ? AppMessages.serverBusy
          : AppMessages.fromServerError(
              rawError,
              statusCode: response.statusCode,
            );

      return ApiResponse(
        statusCode: response.statusCode,
        body: decoded,
        isSuccess: false,
        isUnauthorized: isInvalidAuth,
        errorMessage: errorMessage,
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
    } on HttpException {
      return const ApiResponse(
        statusCode: 0,
        body: {},
        isSuccess: false,
        errorMessage: AppMessages.networkError,
      );
    } on http.ClientException {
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

  void close() {
    _httpClient.close();
  }
}
