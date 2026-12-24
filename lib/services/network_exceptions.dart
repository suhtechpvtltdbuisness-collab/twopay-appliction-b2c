import 'package:dio/dio.dart';

/// A failed API call, with text that is safe to show the customer. Every Dio
/// failure reaches the app as one of these.
class NetworkException extends DioException {
  /// The server's error code, such as `QUOTE_EXPIRED`, or '' when unknown.
  final String code;
  final int? status;

  NetworkException(
    String message, {
    this.code = '',
    this.status,
    required super.requestOptions,
    super.response,
    super.type,
  }) : super(message: message);

  @override
  String get message => super.message!;

  factory NetworkException.from(DioException error) {
    if (error is NetworkException) return error;
    NetworkException build(String message, {String code = ''}) => NetworkException(
      message,
      code: code,
      status: error.response?.statusCode,
      requestOptions: error.requestOptions,
      response: error.response,
      type: error.type,
    );
    final body = error.response?.data;
    if (body is Map && body['success'] == false) {
      final detail = body['error'];
      final code = detail is Map ? '${detail['code'] ?? ''}' : '';
      var message = '${body['message'] ?? ''}';
      final fields = detail is Map ? detail['details'] : null;
      // "Validation failed" alone does not tell the customer what to fix.
      if (code == 'VALIDATION_ERROR' && fields is List && fields.isNotEmpty) {
        final first = fields.first;
        if (first is Map) {
          final field = '${first['field'] ?? ''}'.split('.').last;
          message = '$field: ${first['message']}';
        }
      }
      if (message.isEmpty) message = NetworkExceptions.getErrorMessage(error);
      return build(message, code: code);
    }
    return build(NetworkExceptions.getErrorMessage(error));
  }

  @override
  String toString() => message;
}

class NetworkExceptions {
  static String getErrorMessage(DioException error) {
    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return "Connection timeout, please try again.";
    } else if (error.type == DioExceptionType.connectionError) {
      // Also covers a server that is down or, on web, one that blocks this origin.
      return "Could not reach the server. Check your connection and try again.";
    } else if (error.type == DioExceptionType.badResponse) {
      final statusCode = error.response?.statusCode ?? 0;
      switch (statusCode) {
        case 400:
          return "Bad Request";
        case 401:
          return "Unauthorized, please login again";
        case 403:
          return "Forbidden request";
        case 404:
          return "Not Found";
        case 429:
          return "Too many requests, please wait a moment";
        case 500:
          return "Internal Server Error";
        default:
          return "Server error: $statusCode";
      }
    } else if (error.type == DioExceptionType.cancel) {
      return "Request was cancelled";
    } else {
      return "Unexpected error occurred";
    }
  }
}
