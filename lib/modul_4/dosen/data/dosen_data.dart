import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'dosen_model.dart';

class DosenData {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com/users';
  static final Dio _dio = Dio();

  static Future<List<DosenModel>> getDosen({bool useDio = true}) async {
    return useDio ? getDosenDio() : getDosenHttp();
  }

  static Future<List<DosenModel>> getDosenHttp() async {
    final uri = Uri.parse(_baseUrl);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data dosen (HTTP ${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => DosenModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  static Future<List<DosenModel>> getDosenDio() async {
    final response = await _dio.get(_baseUrl);

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat data dosen (Dio ${response.statusCode})');
    }

    final data = response.data;
    if (data is! List) {
      throw Exception('Format data dosen tidak valid');
    }

    return data
        .map((item) => DosenModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
