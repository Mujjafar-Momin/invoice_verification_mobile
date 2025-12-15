// ignore_for_file: avoid_dynamic_calls
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:invoice_verification_mobile/invoice_verification_mobile.dart';

typedef ErrorCallback = void Function(String message);
typedef TokenRefreshCallback = Future<String?> Function();

/// API service using Dio with interceptors and token refresh.
class ApiNetwork {
  static String baseUrl = '';
  static String token = '';
  static String refreshToken = '';
  static String branchName = '';
  static String appLanguage = 'en';
  static bool showLogs = false;

  static ErrorCallback? errorCallback;
  static TokenRefreshCallback? refreshCallback;

  static final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.json,
    ),
  );

  /// Initialize Dio with interceptors
  static void initialize({
    required String baseUrl,
    required String token,
    String? refreshToken,
    ErrorCallback? onError,
    TokenRefreshCallback? onRefresh,
    bool enableLogs = false,
  }) {
    ApiNetwork.baseUrl = baseUrl;
    ApiNetwork.token = token;
    ApiNetwork.refreshToken = refreshToken ?? '';
    ApiNetwork.errorCallback = onError;
    ApiNetwork.refreshCallback = onRefresh;
    ApiNetwork.showLogs = enableLogs;

    _dio.options.baseUrl = baseUrl;

    _dio.interceptors.clear();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.headers.addAll(_baseHeaders());
          _log('Base URL : ➡️ [${options.method}]', options.uri.toString());
          _log('Headers', jsonEncode(options.headers));
          if (options.data != null) _log('Body', options.data.toString());
          handler.next(options);
        },
        onResponse: (response, handler) {
          _log('⬅️ Response (${response.statusCode})', jsonEncode(response.data));
          handler.next(response);
        },
        onError: (DioException e, handler) async {
          _log('❌ Error', e.message ?? 'Unknown Dio error');

          /// If the refresh token endpoint itself fails, log out the user
          if (e.response?.realUri.pathSegments.contains('refresh-token') == true && e.response?.statusCode == 401) {
            AppLogger.print('Refresh token expired. Logging out user.');
            AppStorage.logOut();
            return;
          }

          // Handle token expiry (401)
          if (e.response?.statusCode == 401 && refreshCallback != null) {
            final newToken = await _tryRefreshToken();

            if (newToken != null && newToken.isNotEmpty) {
              // Retry the failed request
              final retryRequest = e.requestOptions;
              retryRequest.headers['Authorization'] = newToken;
              final cloneResponse = await _dio.fetch(retryRequest);
              return handler.resolve(cloneResponse);
            }
          }
          _handleError(e);
          handler.next(e);
        },
      ),
    );
  }

  // -------------------- Generic Methods --------------------

  static Future<T> getData<T>(
    String endPoint,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _dio.get(endPoint, queryParameters: queryParameters);
    return _parseResponse(response, fromJson);
  }

  static Future<T> postData<T>(
    String endPoint,
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _dio.post(endPoint, data: data, queryParameters: queryParameters);
    return _parseResponse(response, fromJson);
  }

  static Future<T> putData<T>(
    String endPoint,
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final response = await _dio.put(endPoint, data: data, queryParameters: queryParameters);
    return _parseResponse(response, fromJson);
  }

  static Future<T> patchData<T>(
    String endPoint,
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _dio.patch(endPoint, data: data);
    return _parseResponse(response, fromJson);
  }

  static Future<T> deleteData<T>(
    String endPoint,
    Map<String, dynamic> data,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final response = await _dio.delete(endPoint, data: data);
    return _parseResponse(response, fromJson);
  }

  static Future<T> postMultipartData<T>(
    String endPoint,
    Map<String, String> fields,
    String fileParam,
    Uint8List fileData,
    String fileName,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    final formData = FormData.fromMap({...fields, fileParam: MultipartFile.fromBytes(fileData, filename: fileName)});

    final response = await _dio.post(endPoint, data: formData);
    return _parseResponse(response, fromJson);
  }

  /// -------------------- Helpers --------------------

  static Future<T> _parseResponse<T>(Response response, T Function(Map<String, dynamic>) fromJson) async {
    try {
      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        Map<String, dynamic> jsonData;

        if (response.data is Map<String, dynamic>) {
          jsonData = response.data;
        } else if (response.data is String) {
          jsonData = jsonDecode(response.data);
        } else {
          throw Exception('Unexpected response type: ${response.data.runtimeType}');
        }

        final status = jsonData['status'] ?? '';
        final message = jsonData['message'];
        final detail = jsonData['detail'];

        if (status.toLowerCase() == 'success') {
          return fromJson(Map<String, dynamic>.from(jsonData));
        } else {
          String errorMsg = detail != null
              ? detail['message'] ?? message ?? 'Something went wrong.'
              : message ?? 'Something went wrong.';
          throw Exception(errorMsg);
        }
      } else {
        _handleError(response);
        throw Exception('Request failed with status ${response.statusCode}');
      }
    } catch (e, st) {
      _log('❌ Parsing Error', e.toString(), st);
      rethrow;
    }
  }

  static Map<String, String> _baseHeaders() {
    return {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'};
  }

  static Future<String?> _tryRefreshToken() async {
    try {
      _log('🔄 Refreshing token', 'Using refresh token...');
      final newToken = await refreshCallback?.call();
      if (newToken != null && newToken.isNotEmpty) {
        token = newToken;
        _log('✅ Token refreshed', newToken);
        return newToken;
      } else {
        _log('❌ Token refresh failed Else Logout', 'Due to null or empty new token');
        AppStorage.logOut();
      }
    } catch (e, st) {
      AppStorage.logOut();
      _log('❌ Token refresh failed', e.toString(), st);
    }
    return null;
  }

  static void _handleError(dynamic e) {
    String message = 'Something went wrong.';
    if (e != null && e is DioException) {
      final data = e.response?.data;
      if (data is Map && data['detail'] != null) {
        final detail = data['detail'];
        if (detail is Map && detail['message'] != null) {
          message = detail['message'].toString();
        } else {
          message = detail.toString();
        }
      } else if (data is String) {
        message = data;
      } else if (e.message != null) {
        message = e.message.toString();
      }

      if (e.error is SocketException && e.error.toString().contains('Connection refused')) {
        message = 'Server is down. Please try again later.';
      }
    } else if (e != null && e is Response) {
      message = e.data?['message']?.toString() ?? message;
    }

    _log('❌ API Error', message);

    if (errorCallback != null) {
      errorCallback!(message);
    } else {
      AppToast.show(message: message, type: ToastType.error);
    }
  }

  static void _log(String key, String message, [StackTrace? stack]) {
    if (showLogs) {
      log('$key: $message', name: '📘 ApiNetwork', stackTrace: stack);
    }
  }
}
