import 'dart:async';
import 'package:dio/dio.dart';
import '../constants/api_endpoints.dart';
import '../storage/secure_storage.dart';

class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;

  late final Dio dio;
  final SecureStorageService _storage = SecureStorageService();

  Future<void>? _resolveFuture;
  bool _isConnected = false;
  DateTime? _lastFailedProbeAt;

  bool get isConnected => _isConnected;
  String get activeBaseUrl => dio.options.baseUrl;

  String get originUrl => activeBaseUrl.replaceFirst(RegExp(r'/api/?$'), '');

  ApiClient._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: ApiEndpoints.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _storage.getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
      ),
    );
  }

  /// Ensures we discover and cache the first reachable backend gateway URL
  /// (USB adb reverse `127.0.0.1`, LAN IP, or Emulator `10.0.2.2`).
  Future<void> _ensureResolved({bool force = false}) async {
    if (!force && _isConnected) return;
    if (!force &&
        _lastFailedProbeAt != null &&
        DateTime.now().difference(_lastFailedProbeAt!) <
            const Duration(seconds: 8)) {
      return;
    }

    if (force) {
      _resolveFuture = null;
    }
    _resolveFuture ??= _discoverWorkingGateway();
    await _resolveFuture;
  }

  Future<bool> rediscoverGateway() async {
    _isConnected = false;
    _lastFailedProbeAt = null;
    await _ensureResolved(force: true);
    return _isConnected;
  }

  Future<void> _discoverWorkingGateway() async {
    final candidates = ApiEndpoints.candidateBaseUrls;
    if (candidates.isEmpty) return;

    final completer = Completer<String?>();
    var remaining = candidates.length;

    for (final base in candidates) {
      final probe = Dio(
        BaseOptions(
          baseUrl: base,
          connectTimeout: const Duration(milliseconds: 1800),
          receiveTimeout: const Duration(milliseconds: 1800),
        ),
      );
      probe.get(ApiEndpoints.health).then((res) {
        if (!completer.isCompleted && res.statusCode == 200) {
          completer.complete(base);
        }
      }).catchError((_) {
        // Ignore unreachable host candidate
      }).whenComplete(() {
        probe.close(force: true);
        remaining--;
        if (remaining == 0 && !completer.isCompleted) {
          completer.complete(null);
        }
      });
    }

    final winner = await completer.future;
    if (winner != null) {
      dio.options.baseUrl = winner;
      _isConnected = true;
      _lastFailedProbeAt = null;
    } else {
      _isConnected = false;
      _lastFailedProbeAt = DateTime.now();
    }
    _resolveFuture = null;
  }

  bool _isConnectivityError(DioException e) {
    return e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.sendTimeout;
  }

  Future<Response<T>> _withAutoFailover<T>(
    Future<Response<T>> Function() call,
  ) async {
    await _ensureResolved();
    try {
      final res = await call();
      _isConnected = true;
      return res;
    } on DioException catch (e) {
      if (_isConnectivityError(e)) {
        final recovered = await rediscoverGateway();
        if (recovered) {
          return await call();
        }
      }
      rethrow;
    }
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _withAutoFailover(
      () => dio.get(path, queryParameters: queryParameters),
    );
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return _withAutoFailover(
      () => dio.post(path, data: data, queryParameters: queryParameters),
    );
  }

  Future<Response> put(
    String path, {
    dynamic data,
  }) async {
    return _withAutoFailover(() => dio.put(path, data: data));
  }

  Future<Response> delete(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return _withAutoFailover(
      () => dio.delete(path, queryParameters: queryParameters),
    );
  }

  /// Extracts readable error text returned by Go microservices API.
  static String extractErrorMessage(Object error, String fallback) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final msg = data['error'] ?? data['message'];
        if (msg != null && msg.toString().trim().isNotEmpty) {
          return msg.toString().trim();
        }
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.connectionError) {
        return 'Cannot reach MCU backend server on port 8000. Ensure backend is running.';
      }
    }
    return fallback;
  }
}
