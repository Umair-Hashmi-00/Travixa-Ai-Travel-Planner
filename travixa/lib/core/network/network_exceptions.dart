import 'package:dio/dio.dart';

/// Represents every failure category the UI needs to distinguish between,
/// so screens can show the right empty/error/retry state instead of a
/// generic "something went wrong" message.
enum NetworkFailureType {
  noConnection,
  timeout,
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  serverError,
  cancelled,
  unknown,
}

class NetworkExceptions implements Exception {
  const NetworkExceptions(this.type, this.message);

  final NetworkFailureType type;
  final String message;

  static NetworkExceptions fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkExceptions(
          NetworkFailureType.timeout,
          'The request timed out. Please check your connection and try again.',
        );
      case DioExceptionType.connectionError:
        return const NetworkExceptions(
          NetworkFailureType.noConnection,
          'No internet connection. Some features may be unavailable offline.',
        );
      case DioExceptionType.cancel:
        return const NetworkExceptions(
          NetworkFailureType.cancelled,
          'Request was cancelled.',
        );
      case DioExceptionType.badResponse:
        return _fromStatusCode(e.response?.statusCode);
      default:
        return const NetworkExceptions(
          NetworkFailureType.unknown,
          'Something went wrong. Please try again.',
        );
    }
  }

  static NetworkExceptions _fromStatusCode(int? code) {
    switch (code) {
      case 400:
        return const NetworkExceptions(NetworkFailureType.badRequest, 'Invalid request.');
      case 401:
        return const NetworkExceptions(
            NetworkFailureType.unauthorized, 'Your session has expired. Please sign in again.');
      case 403:
        return const NetworkExceptions(NetworkFailureType.forbidden, 'Access denied.');
      case 404:
        return const NetworkExceptions(NetworkFailureType.notFound, 'The requested resource was not found.');
      case 500:
      case 502:
      case 503:
        return const NetworkExceptions(NetworkFailureType.serverError, 'Server error. Please try again later.');
      default:
        return const NetworkExceptions(NetworkFailureType.unknown, 'Something went wrong. Please try again.');
    }
  }

  @override
  String toString() => message;
}
