import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class AuthInterceptor extends Interceptor {
  final _log = Logger();
  final String _mockToken = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.dummy_token';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log.i('DIO REQUEST [${options.method}] => PATH: ${options.path}');
    options.headers['Authorization'] = 'Bearer $_mockToken';
    options.headers['Content-Type'] = 'application/json';
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log.i(
      'DIO RESPONSE [${response.statusCode}] => PATH: ${response.requestOptions.path}',
    );
    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log.e(
      'DIO ERROR [${err.response?.statusCode}] => PATH: ${err.requestOptions.path}',
    );
    super.onError(err, handler);
  }
}
