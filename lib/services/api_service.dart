import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../constants/app_keys.dart';
import '../utils/logger.dart';
import 'sharedpreferences_service.dart';
import '../utils/session_mannager.dart';
import 'network_exceptions.dart';

class ApiService {
  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: ApiConstants.baseUrl,
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            headers: {
              "Accept": "application/json",
              "Content-Type": "application/json",
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              final prefs = await SharedPreferencesService.getInstance();
              final token = prefs.getString(AppKeys.token);
              if (token != null && token.isNotEmpty) {
                options.headers['Authorization'] = 'Bearer $token';
              }
              // Bodies and headers carry OTPs, tokens and personal details, so
              // they are never logged.
              appLog("📤 ${options.method} ${options.path}");
              handler.next(options);
            },
            onResponse: (response, handler) {
              appLog("✅ ${response.statusCode} ${response.requestOptions.path}");
              // Every answer is a `{success, data}` envelope.
              final body = response.data;
              if (body is Map && body['success'] == true) {
                return handler.next(response);
              }
              handler.reject(
                NetworkException(
                  'Unexpected response from the server',
                  requestOptions: response.requestOptions,
                  response: response,
                ),
              );
            },
            onError: (e, handler) async {
              final options = e.requestOptions;
              appLog("❌ ${e.response?.statusCode} ${options.path}");
              try {
                if (_needsRefresh(e)) {
                  if (await _refresh()) {
                    // The rejected call was never processed, so it is safe
                    // to send again, once.
                    options.extra['retried'] = true;
                    return handler.resolve(await dio.fetch(options));
                  }
                } else if (_isSessionDead(e)) {
                  await SessionManager.forceLogout();
                } else if (_canRetry(e)) {
                  options.extra['retried'] = true;
                  return handler.resolve(await dio.fetch(options));
                }
              } on DioException catch (retryError) {
                return handler.next(NetworkException.from(retryError));
              }
              handler.next(NetworkException.from(e));
            },
          ),
        );

  static String _errorCode(DioException e) {
    final body = e.response?.data;
    final error = body is Map ? body['error'] : null;
    return error is Map ? '${error['code']}' : '';
  }

  static bool _needsRefresh(DioException e) =>
      e.response?.statusCode == 401 &&
      e.requestOptions.extra['retried'] != true &&
      // A 401 from the sign-in endpoints themselves is a real answer.
      (!e.requestOptions.path.startsWith('/b2c/auth/') ||
          e.requestOptions.path == ApiConstants.me);

  static bool _isSessionDead(DioException e) =>
      _errorCode(e) == 'ACCOUNT_DISABLED' ||
      _errorCode(e) == 'SESSION_REVOKED';

  /// Only reads are repeated after a timeout. Repeating a booking or payment
  /// request could create it twice.
  static bool _canRetry(DioException e) =>
      e.requestOptions.method == 'GET' &&
      e.requestOptions.extra['retried'] != true &&
      (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout);

  static Future<bool>? _refreshing;

  /// Each refresh token works once, so concurrent 401s share one refresh.
  static Future<bool> _refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  static Future<bool> _doRefresh() async {
    final prefs = await SharedPreferencesService.getInstance();
    final token = prefs.getString(AppKeys.refreshToken);
    if (token == null || token.isEmpty) {
      await SessionManager.forceLogout();
      return false;
    }
    try {
      final response = await dio.post(
        ApiConstants.refreshToken,
        data: {'refreshToken': token},
      );
      await saveTokens(response.data['data']);
      return true;
    } on DioException catch (e) {
      // Offline or a server fault keeps the session for a later attempt.
      final status = e.response?.statusCode;
      if (status == 400 || status == 401 || status == 403) {
        await SessionManager.forceLogout();
      }
      return false;
    }
  }

  static Future<void> saveTokens(dynamic data) async {
    final prefs = await SharedPreferencesService.getInstance();
    final access = data['accessToken'];
    final refresh = data['refreshToken'];
    if (access is String) await prefs.setString(AppKeys.token, access);
    if (refresh is String) {
      await prefs.setString(AppKeys.refreshToken, refresh);
    }
  }
}
