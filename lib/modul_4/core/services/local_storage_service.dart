import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../dosen/data/dosen_model.dart';
import '../../mahasiswa/data/mahasiswa_model.dart';

class LocalStorageService {
  static const String _tokenKey = 'auth_token';
  static const String _userIdKey = 'saved_user_id';
  static const String _usernameKey = 'saved_username';
  static const String _savedUsersKey = 'saved_users';
  static const String _dosenCacheKey = 'dosen_cache';
  static const String _dosenLastSyncKey = 'dosen_last_sync';
  static const String _mahasiswaCacheKey = 'mahasiswa_cache';
  static const String _mahasiswaLastSyncKey = 'mahasiswa_last_sync';
  static const String _savedMahasiswaUsersKey = 'saved_mahasiswa_users';
  static const String _savedMahasiswaAktifUsersKey =
      'saved_mahasiswa_aktif_users';
  static const String _selectedMahasiswaIdKey = 'selected_mahasiswa_id';
  static const String _selectedMahasiswaNameKey = 'selected_mahasiswa_name';

  Future<void> saveSelectedUser({
    required String userId,
    required String username,
    required String token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, userId);
    await prefs.setString(_usernameKey, username);
    await prefs.setString(_tokenKey, token);
  }

  Future<Map<String, String?>> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userId = prefs.getString(_userIdKey);
    final username = prefs.getString(_usernameKey);
    final token = prefs.getString(_tokenKey);

    return {'userId': userId, 'username': username, 'token': token};
  }

  Future<void> clearSelectedUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_usernameKey);
    await prefs.remove(_tokenKey);
  }

  Future<void> saveUsers(List<Map<String, String>> users) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = users
        .map(
          (item) => {
            'userId': item['userId'] ?? '',
            'username': item['username'] ?? '',
            'token': item['token'] ?? '',
          },
        )
        .toList();

    await prefs.setString(_savedUsersKey, jsonEncode(payload));
  }

  Future<List<Map<String, String>>> getSavedUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedUsersKey);
    if (raw == null || raw.isEmpty) return <Map<String, String>>[];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return <Map<String, String>>[];

    return decoded
        .whereType<Map>()
        .map(
          (item) => {
            'userId': item['userId']?.toString() ?? '',
            'username': item['username']?.toString() ?? '',
            'token': item['token']?.toString() ?? '',
          },
        )
        .toList();
  }

  Future<void> saveDosenCache(List<DosenModel> dosenList) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = dosenList.map((dosen) => dosen.toJson()).toList();

    await prefs.setString(_dosenCacheKey, jsonEncode(payload));
    await prefs.setString(_dosenLastSyncKey, DateTime.now().toIso8601String());
  }

  Future<List<DosenModel>> getDosenCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dosenCacheKey);
    if (raw == null || raw.isEmpty) return <DosenModel>[];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return <DosenModel>[];

    return decoded
        .whereType<Map>()
        .map((item) => DosenModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<DateTime?> getDosenLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_dosenLastSyncKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> clearDosenCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dosenCacheKey);
    await prefs.remove(_dosenLastSyncKey);
  }

  Future<void> saveMahasiswaCache(List<MahasiswaModel> mahasiswaList) async {
    final prefs = await SharedPreferences.getInstance();
    final payload = mahasiswaList.map((item) => item.toJson()).toList();

    await prefs.setString(_mahasiswaCacheKey, jsonEncode(payload));
    await prefs.setString(
      _mahasiswaLastSyncKey,
      DateTime.now().toIso8601String(),
    );
  }

  Future<List<MahasiswaModel>> getMahasiswaCache() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mahasiswaCacheKey);
    if (raw == null || raw.isEmpty) return <MahasiswaModel>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <MahasiswaModel>[];

      return decoded
          .whereType<Map>()
          .map(
            (item) => MahasiswaModel.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    } catch (_) {
      return <MahasiswaModel>[];
    }
  }

  Future<DateTime?> getMahasiswaLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mahasiswaLastSyncKey);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> clearMahasiswaCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_mahasiswaCacheKey);
    await prefs.remove(_mahasiswaLastSyncKey);
  }

  Future<void> saveSelectedMahasiswa(MahasiswaModel mahasiswa) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedMahasiswaIdKey, mahasiswa.id.toString());
    await prefs.setString(_selectedMahasiswaNameKey, mahasiswa.displayName);
  }

  Future<Map<String, String?>> getSelectedMahasiswa() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getString(_selectedMahasiswaIdKey),
      'name': prefs.getString(_selectedMahasiswaNameKey),
    };
  }

  Future<void> clearSelectedMahasiswa() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedMahasiswaIdKey);
    await prefs.remove(_selectedMahasiswaNameKey);
  }

  Future<void> saveMahasiswaUsers(List<Map<String, String>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedMahasiswaUsersKey, jsonEncode(users));
  }

  Future<List<Map<String, String>>> getSavedMahasiswaUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedMahasiswaUsersKey);
    if (raw == null || raw.isEmpty) return <Map<String, String>>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, String>>[];

      return decoded
          .whereType<Map>()
          .map(
            (item) => {
              'id': item['id']?.toString() ?? '',
              'name': item['name']?.toString() ?? '',
              'nim': item['nim']?.toString() ?? '',
            },
          )
          .toList();
    } catch (_) {
      return <Map<String, String>>[];
    }
  }

  Future<void> saveMahasiswaAktifUsers(List<Map<String, String>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_savedMahasiswaAktifUsersKey, jsonEncode(users));
  }

  Future<List<Map<String, String>>> getSavedMahasiswaAktifUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_savedMahasiswaAktifUsersKey);
    if (raw == null || raw.isEmpty) return <Map<String, String>>[];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <Map<String, String>>[];

      return decoded
          .whereType<Map>()
          .map(
            (item) => {
              'id': item['id']?.toString() ?? '',
              'name': item['name']?.toString() ?? '',
              'nim': item['nim']?.toString() ?? '',
            },
          )
          .toList();
    } catch (_) {
      return <Map<String, String>>[];
    }
  }
}
