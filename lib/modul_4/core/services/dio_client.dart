import 'package:dio/dio.dart';

class DioClient {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com';

  DioClient() : _dio = Dio(_options);

  static final BaseOptions _options = BaseOptions(
    baseUrl: baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    sendTimeout: const Duration(seconds: 10),
  );

  final Dio _dio;

  Dio get dio => _dio;
}
