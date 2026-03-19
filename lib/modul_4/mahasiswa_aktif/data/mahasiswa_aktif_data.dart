import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;

import 'mahasiswa_aktif_model.dart';

class MahasiswaAktifData {
  static const _baseUrl = 'https://jsonplaceholder.typicode.com/posts';
  static const int _maxItems = 40;
  static final Dio _dio = Dio();

  static Future<List<MahasiswaAktifModel>> getMahasiswaAktif({
    bool useDio = true,
  }) {
    return useDio ? getMahasiswaAktifDio() : getMahasiswaAktifHttp();
  }

  static Future<List<MahasiswaAktifModel>> getMahasiswaAktifHttp() async {
    final uri = Uri.parse(_baseUrl);
    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat data mahasiswa aktif (HTTP ${response.statusCode})',
      );
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    final mahasiswa = data
        .map(
          (item) => MahasiswaAktifModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    return _normalize(mahasiswa);
  }

  static Future<List<MahasiswaAktifModel>> getMahasiswaAktifDio() async {
    final response = await _dio.get(_baseUrl);

    if (response.statusCode != 200) {
      throw Exception(
        'Gagal memuat data mahasiswa aktif (Dio ${response.statusCode})',
      );
    }

    final data = response.data;
    if (data is! List) {
      throw Exception('Format data mahasiswa aktif tidak valid');
    }

    final mahasiswa = data
        .map(
          (item) => MahasiswaAktifModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
    return _normalize(mahasiswa);
  }

  static List<MahasiswaAktifModel> _normalize(List<MahasiswaAktifModel> list) {
    list.sort((a, b) => a.id.compareTo(b.id));
    return list.take(_maxItems).toList();
  }
}
