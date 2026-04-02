import 'dart:convert';

import '../../core/services/dio_client.dart';
import 'package:dio/dio.dart';

import 'dosen_model.dart';

class DosenData {
  DosenData({required DioClient dioClient}) : _dio = dioClient.dio;

  final Dio _dio;
  static const _endpoint = '/users';

  Future<List<DosenModel>> getDosen() async {
    final response = await _dio.get(_endpoint);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data dosen (${response.statusCode})');
    }

    final dynamic rawData = response.data;
    final List<dynamic> data = rawData is String
        ? jsonDecode(rawData) as List<dynamic>
        : (rawData as List<dynamic>);

    return data
        .map((item) => DosenModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
