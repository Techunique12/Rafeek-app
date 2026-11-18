import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:rafeek_app/api/api_checker.dart';
import 'package:rafeek_app/core/models/error_response.dart';
import 'package:rafeek_app/util/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient extends GetxService {
  final String appBaseUrl;
  final SharedPreferences sharedPreferences;

  static const String noInternetMessage = 'no_internet_connection_message';
  static const String timeoutMessage = 'connection_timeout';
  static const String unexpectedErrorMessage = 'something_went_wrong';

  final int timeoutInSeconds = 30;

  String? token;

  late Map<String, String> _mainHeaders;

  ApiClient({required this.appBaseUrl, required this.sharedPreferences}) {
    token = sharedPreferences.getString(AppConstants.token);

    debugPrint('Token: $token');

    updateHeader(token);
  }

  // Current language
  String get _currentLanguageCode {
    final languageCode =
        Get.locale?.languageCode ??
        PlatformDispatcher.instance.locale.languageCode;

    return ['ar', 'en'].contains(languageCode) ? languageCode : 'en';
  }

  // Headers used in every request
  Map<String, String> get _requestHeaders => {
    ..._mainHeaders,
    'Accept-Language': _currentLanguageCode,
  };

  void updateHeader(String? token) {
    _mainHeaders = {
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<Response> getData(
    String uri, {
    bool handleError = true,
    bool showError = true,
  }) async {
    try {
      debugPrint(
        '====> API Call: $uri\n'
        'Header: $_requestHeaders',
      );

      final http.Response response = await _sendWithRetry(
        () => http.get(Uri.parse(appBaseUrl + uri), headers: _requestHeaders),
      );

      debugPrint(
        '====> API Response: '
        '[${response.statusCode}] $uri',
      );

      return handleResponse(response, uri, handleError, showError);
    } on http.ClientException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on SocketException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on TimeoutException catch (e, stackTrace) {
      return _handleTimeoutError(e, stackTrace, uri, handleError, showError);
    } catch (e, stackTrace) {
      return _handleUnexpectedError(e, stackTrace, uri, handleError, showError);
    }
  }

  Future<Response> postData(
    String uri,
    dynamic body, {
    bool handleError = true,
    bool showError = true,
  }) async {
    try {
      debugPrint(
        '====> API Call: $uri\n'
        'Header: $_requestHeaders',
      );

      debugPrint('====> API Body: $body');

      final http.Response response = await _sendWithRetry(
        () => http.post(
          Uri.parse(appBaseUrl + uri),
          body: jsonEncode(body),
          headers: _requestHeaders,
        ),
      );

      debugPrint(
        '====> API Response: '
        '[${response.statusCode}] $uri',
      );

      debugPrint('====> API Response Body: ${response.body}');

      return handleResponse(response, uri, handleError, showError);
    } on http.ClientException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on SocketException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on TimeoutException catch (e, stackTrace) {
      return _handleTimeoutError(e, stackTrace, uri, handleError, showError);
    } catch (e, stackTrace) {
      return _handleUnexpectedError(e, stackTrace, uri, handleError, showError);
    }
  }

  Future<Response> putData(
    String uri,
    dynamic body, {
    bool handleError = true,
    bool showError = true,
  }) async {
    try {
      debugPrint(
        '====> API Call: $uri\n'
        'Header: $_requestHeaders',
      );

      debugPrint('====> API Body: $body');

      final http.Response response = await _sendWithRetry(
        () => http.put(
          Uri.parse(appBaseUrl + uri),
          body: jsonEncode(body),
          headers: _requestHeaders,
        ),
      );

      debugPrint(
        '====> API Response: '
        '[${response.statusCode}] $uri',
      );

      debugPrint('====> API Response Body: ${response.body}');

      return handleResponse(response, uri, handleError, showError);
    } on http.ClientException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on SocketException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on TimeoutException catch (e, stackTrace) {
      return _handleTimeoutError(e, stackTrace, uri, handleError, showError);
    } catch (e, stackTrace) {
      return _handleUnexpectedError(e, stackTrace, uri, handleError, showError);
    }
  }

  Future<Response> deleteData(
    String uri, {
    bool handleError = true,
    bool showError = true,
    dynamic body,
  }) async {
    try {
      debugPrint(
        '====> API Call: $uri\n'
        'Header: $_requestHeaders',
      );

      debugPrint('====> API Body: $body');

      final http.Response response = await _sendWithRetry(
        () => http.delete(
          Uri.parse(appBaseUrl + uri),
          headers: _requestHeaders,
          body: body == null ? null : jsonEncode(body),
        ),
      );

      debugPrint('====> API Response: [${response.statusCode}] $uri');

      debugPrint('====> API Response Body: ${response.body}');

      return handleResponse(response, uri, handleError, showError);
    } on http.ClientException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on SocketException catch (e, stackTrace) {
      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on TimeoutException catch (e, stackTrace) {
      return _handleTimeoutError(e, stackTrace, uri, handleError, showError);
    } catch (e, stackTrace) {
      return _handleUnexpectedError(e, stackTrace, uri, handleError, showError);
    }
  }

  Response _handleNetworkError(
    Object error,
    StackTrace stackTrace,
    String uri,
    bool handleError,
    bool showError,
  ) {
    debugPrint('NETWORK ERROR');
    debugPrint('URI: $uri');
    debugPrint('Error: $error');

    final Response response = const Response(
      statusCode: 0,
      statusText: noInternetMessage,
    );

    if (handleError) {
      ApiChecker.checkApi(response, showError: showError);
    }

    return response;
  }

  Response _handleTimeoutError(
    Object error,
    StackTrace stackTrace,
    String uri,
    bool handleError,
    bool showError,
  ) {
    debugPrint('TIMEOUT ERROR');
    debugPrint('URI: $uri');
    debugPrint('Error: $error');

    final Response response = const Response(
      statusCode: -1,
      statusText: timeoutMessage,
    );

    if (handleError) {
      ApiChecker.checkApi(response, showError: showError);
    }

    return response;
  }

  Response _handleUnexpectedError(
    Object error,
    StackTrace stackTrace,
    String uri,
    bool handleError,
    bool showError,
  ) {
    debugPrint('UNEXPECTED ERROR');
    debugPrint('URI: $uri');
    debugPrint('Error: $error');

    debugPrintStack(stackTrace: stackTrace);

    final Response response = const Response(
      statusCode: -2,
      statusText: unexpectedErrorMessage,
    );

    if (handleError) {
      ApiChecker.checkApi(response, showError: showError);
    }

    return response;
  }

  Response handleResponse(
    http.Response response,
    String uri,
    bool handleError,
    bool showError,
  ) {
    dynamic body;

    try {
      if (response.body.isNotEmpty) {
        body = jsonDecode(response.body);
      }
    } catch (e) {
      debugPrint('JSON Decode Error: $e');
    }

    final Response response0 = Response(
      body: body ?? response.body,
      bodyString: response.body,
      headers: response.headers,
      statusCode: response.statusCode,
      statusText: response.reasonPhrase,
    );

    final int statusCode = response0.statusCode ?? 0;

    final bool isSuccess = statusCode >= 200 && statusCode < 300;

    Response finalResponse = response0;

    if (!isSuccess && response0.body != null && response0.body is! String) {
      final String bodyString = response0.body.toString();

      // Laravel style:
      // {errors: [{code: ..., message: ...}]}

      if (bodyString.startsWith('{errors: [{code:')) {
        try {
          final ErrorResponse errorResponse = ErrorResponse.fromJson(
            response0.body,
          );

          finalResponse = Response(
            statusCode: response0.statusCode,
            body: response0.body,
            statusText: errorResponse.errors?.isNotEmpty == true
                ? errorResponse.errors!.first.message
                : response0.statusText,
          );
        } catch (e) {
          debugPrint('ErrorResponse parsing failed: $e');
        }
      }
      // {message: ...}
      else if (bodyString.startsWith('{message')) {
        finalResponse = Response(
          statusCode: response0.statusCode,
          body: response0.body,
          statusText:
              response0.body['message']?.toString() ?? response0.statusText,
        );
      }
    }

    log(
      '====> API Response: '
      '[${finalResponse.statusCode}] $uri\n'
      '${finalResponse.body}',
    );

    if (handleError && !isSuccess) {
      ApiChecker.checkApi(finalResponse, showError: showError);
    }

    return finalResponse;
  }

  Future<Response> postMultipartData(
    String uri, {
    required File file,
    String fieldName = 'image',
    bool handleError = true,
    bool showError = true,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(appBaseUrl + uri),
      );

      final headers = Map<String, String>.from(_requestHeaders);

      // Let MultipartRequest set Content-Type with boundary.
      headers.removeWhere((key, value) => key.toLowerCase() == 'content-type');

      request.headers.addAll(headers);

      request.files.add(
        await http.MultipartFile.fromPath(
          fieldName,
          file.path,
          filename: file.path.split(Platform.pathSeparator).last,
        ),
      );

      debugPrint('====> API Multipart Call: $uri');
      debugPrint('====> API Multipart Headers: $headers');
      debugPrint('====> API File: ${file.path}');

      final streamedResponse = await _sendMultipartWithRetry(request);

      final response = await http.Response.fromStream(streamedResponse);

      debugPrint(
        '====> API Response: '
        '[${response.statusCode}] $uri',
      );

      debugPrint('====> API Response Body: ${response.body}');

      return handleResponse(response, uri, handleError, showError);
    } on http.ClientException catch (e, stackTrace) {
      debugPrint('Multipart ClientException: $e');
      debugPrintStack(stackTrace: stackTrace);

      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on SocketException catch (e, stackTrace) {
      debugPrint('Multipart SocketException: $e');
      debugPrintStack(stackTrace: stackTrace);

      return _handleNetworkError(e, stackTrace, uri, handleError, showError);
    } on TimeoutException catch (e, stackTrace) {
      debugPrint('Multipart TimeoutException: $e');
      debugPrintStack(stackTrace: stackTrace);

      return _handleTimeoutError(e, stackTrace, uri, handleError, showError);
    } catch (e, stackTrace) {
      debugPrint('Multipart Unexpected Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      return _handleUnexpectedError(e, stackTrace, uri, handleError, showError);
    }
  }

  Future<http.StreamedResponse> _sendMultipartWithRetry(
    http.MultipartRequest request,
  ) async {
    final streamedRequest = await request.send().timeout(
      Duration(seconds: timeoutInSeconds),
    );

    return streamedRequest;
  }

  Future<http.Response> _sendWithRetry(
    Future<http.Response> Function() request, {
    int maxRetries = 1,
  }) async {
    for (int attempt = 0; ; attempt++) {
      try {
        return await request().timeout(Duration(seconds: timeoutInSeconds));
      } on SocketException {
        if (attempt >= maxRetries) rethrow;
      } on TimeoutException {
        if (attempt >= maxRetries) rethrow;
      } on http.ClientException catch (e) {
        final message = e.message.toLowerCase();

        final isConnectionError =
            message.contains('failed host lookup') ||
            message.contains('connection refused') ||
            message.contains('network is unreachable') ||
            message.contains('connection reset');

        if (!isConnectionError || attempt >= maxRetries) {
          rethrow;
        }
      }

      await Future.delayed(const Duration(seconds: 1));
    }
  }
}
