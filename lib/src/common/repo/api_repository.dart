import 'package:dio/dio.dart';
import 'package:conceps/src/common/services/dio_interceptor.dart';
import 'package:conceps/src/common/constants/api_constants.dart';

class ApiRepository {
  // Singleton pattern - one Dio instance shared across the app
  ApiRepository._internal();
  static final ApiRepository _instance = ApiRepository._internal();
  factory ApiRepository() => _instance;

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.add(AuthInterceptor());

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
  }) async {
    return await _dio.post(path, data: data, queryParameters: queryParameters);
  }
}
