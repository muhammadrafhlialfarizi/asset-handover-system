import 'package:dio/dio.dart';
import 'package:dio/browser.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;

class ApiClient {
  // Ganti port jika Frappe berjalan di port berbeda
  static const String baseUrl = 'http://asset.localhost:8000';

  static final Dio _dio = Dio();

  static Dio get instance {
    _dio.options = BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
    );

    // withCredentials = true wajib untuk Flutter Web agar browser
    // mengirim session cookie Frappe ke setiap request
    if (kIsWeb) {
      _dio.httpClientAdapter = BrowserHttpClientAdapter()
        ..withCredentials = true;
    }

    // Interceptor: tampilkan error dengan pesan yang jelas
    _dio.interceptors.clear();
    _dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) {
          final message = _extractErrorMessage(error);
          Get.snackbar(
            'Error',
            message,
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 4),
          );
          handler.next(error);
        },
      ),
    );

    return _dio;
  }

  // Frappe membungkus error dalam field "_server_messages" atau "exception"
  static String _extractErrorMessage(DioException error) {
    try {
      final data = error.response?.data;
      if (data is Map) {
        // Coba ambil dari _server_messages (format Frappe)
        final serverMessages = data['_server_messages'];
        if (serverMessages != null) {
          // serverMessages adalah JSON string dari list
          final decoded = serverMessages.toString();
          final match = RegExp(r'"message":\s*"([^"]+)"').firstMatch(decoded);
          if (match != null) return match.group(1) ?? 'Terjadi kesalahan.';
        }
        // Fallback ke exception message
        final exc = data['exception']?.toString() ?? '';
        if (exc.isNotEmpty) {
          final parts = exc.split(':');
          return parts.length > 1 ? parts.last.trim() : exc;
        }
      }
    } catch (_) {}
    return error.message ?? 'Terjadi kesalahan pada jaringan.';
  }
}
