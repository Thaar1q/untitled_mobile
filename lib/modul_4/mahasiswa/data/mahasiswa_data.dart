import 'dart:convert';

import '../../core/services/dio_client.dart';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'mahasiswa_model.dart';

class MahasiswaData {
  MahasiswaData({required DioClient dioClient}) : _dio = dioClient.dio;

  static const _endpoint = '/comments';
  static const int _maxItems = 60;
  final Dio _dio;

  Future<List<MahasiswaModel>> getMahasiswa({bool useDio = true}) {
    return useDio ? getMahasiswaDio() : getMahasiswaHttp();
  }

  Future<List<MahasiswaModel>> getMahasiswaHttp() async {
    final uri = Uri.parse('${DioClient.baseUrl}$_endpoint');
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat data mahasiswa (HTTP ${response.statusCode})',
      );
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final mahasiswa = data
        .map((item) => MahasiswaModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return _normalize(mahasiswa);
  }

  Future<List<MahasiswaModel>> getMahasiswaDio() async {
    final response = await _dio.get(_endpoint);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat data mahasiswa (Dio ${response.statusCode})',
      );
    }

    final data = response.data;
    if (data is! List) {
      throw Exception('Format data mahasiswa tidak valid');
    }

    final mahasiswa = data
        .map((item) => MahasiswaModel.fromJson(item as Map<String, dynamic>))
        .toList();
    return _normalize(mahasiswa);
  }

  List<MahasiswaModel> _normalize(List<MahasiswaModel> list) {
    list.sort((a, b) => a.id.compareTo(b.id));
    return list.take(_maxItems).toList();
  }
}
