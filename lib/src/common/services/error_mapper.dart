import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ErrorMapper {
  static String map(dynamic error) {
    if (error is String) return error;

    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-phone-number':
          return "The phone number entered is not valid.";
        case 'user-disabled':
          return "This user account has been disabled.";
        case 'too-many-requests':
          return "Too many attempts. Please try again later.";
        case 'session-expired':
          return "Your session has expired. Please request a new OTP.";
        case 'invalid-verification-code':
          return "The OTP you entered is incorrect. Please try again.";
        case 'network-request-failed':
          return "Check your internet connection and try again.";
        default:
          return error.message ??
              "An unexpected authentication error occurred.";
      }
    }

    if (error is DioException) {
      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.receiveTimeout:
          return "Server is taking too long to respond. Check your internet.";
        case DioExceptionType.connectionError:
          return "Cannot connect to server. Please check your internet.";
        case DioExceptionType.badResponse:
          final statusCode = error.response?.statusCode;
          if (statusCode == 404) {
            return "The requested data was not found.";
          }
          if (statusCode == 500) {
            return "Server error. We're working to fix it!";
          }
          return "Server returned an error. Please try again later.";
        default:
          return "Something went wrong with the network. Please try again.";
      }
    }

    return "Something went wrong. Please try again later.";
  }
}
