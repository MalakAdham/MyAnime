
import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  factory ApiException.fromDioException(DioException e) {
    if (e.type == DioExceptionType.badResponse) {
      final response = e.response;
      final code = response?.statusCode;

      String? detail;

      final responseData = response?.data;

      if (responseData is Map) {
        final errors = responseData['errors'];

        if (errors is List && errors.isNotEmpty) {
          final firstError = errors[0];

          if (firstError is Map) {
            final value = firstError['detail'];

            if (value is String && value.isNotEmpty) {
              detail = value;
            }
          }
        }
      }

      if (code == 400 || code == 406) {
        return ApiException(
          detail ?? 'Invalid request. Please check your request parameters.',
          statusCode: code,
        );
      }

      return ApiException(
        detail ?? 'Request failed. Please try again.',
        statusCode: code,
      );
    }

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return const ApiException('Connection timed out. Please try again.');
      case DioExceptionType.sendTimeout:
        return const ApiException('Sending the request took too long.');
      case DioExceptionType.receiveTimeout:
        return const ApiException('The server took too long to respond.');
      case DioExceptionType.transformTimeout:
        return const ApiException('Processing the response took too long.');
      case DioExceptionType.connectionError:
        return const ApiException('No internet connection.');
      case DioExceptionType.cancel:
        return const ApiException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const ApiException('Secure connection failed (bad certificate).');
      case DioExceptionType.unknown:
        return const ApiException('Something went wrong. Please try again.');
      case DioExceptionType.badResponse:
        return const ApiException('Request failed. Please try again.');
    }
  }

  @override
  String toString() => message;
}
