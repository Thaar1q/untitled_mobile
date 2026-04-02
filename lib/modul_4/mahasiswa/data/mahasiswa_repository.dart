import '../../core/services/local_storage_service.dart';
import 'mahasiswa_data.dart';
import 'mahasiswa_model.dart';

class MahasiswaFetchResult {
  const MahasiswaFetchResult({
    required this.data,
    required this.isFromCache,
    required this.lastSync,
  });

  final List<MahasiswaModel> data;
  final bool isFromCache;
  final DateTime? lastSync;
}

class MahasiswaRepository {
  static const int _maxSavedMahasiswa = 25;

  MahasiswaRepository({
    required MahasiswaData remoteDataSource,
    required LocalStorageService localStorage,
  }) : _remoteDataSource = remoteDataSource,
       _localStorage = localStorage;

  final MahasiswaData _remoteDataSource;
  final LocalStorageService _localStorage;

  Future<MahasiswaFetchResult> getMahasiswa({bool forceRefresh = false}) async {
    final cached = await _localStorage.getMahasiswaCache();
    if (!forceRefresh && cached.isNotEmpty) {
      return _resolveFetchWithFallback(cached);
    }

    return _resolveFetchWithFallback(cached);
  }

  Future<MahasiswaFetchResult> _resolveFetchWithFallback(
    List<MahasiswaModel> cached,
  ) async {
    try {
      final fresh = await _remoteDataSource.getMahasiswa();
      await _localStorage.saveMahasiswaCache(fresh);
      return MahasiswaFetchResult(
        data: fresh,
        isFromCache: false,
        lastSync: await _localStorage.getMahasiswaLastSync(),
      );
    } catch (_) {
      if (cached.isNotEmpty) {
        return MahasiswaFetchResult(
          data: cached,
          isFromCache: true,
          lastSync: await _localStorage.getMahasiswaLastSync(),
        );
      }
      rethrow;
    }
  }

  Future<bool> saveMahasiswa(MahasiswaModel mahasiswa) async {
    final result = await toggleSavedMahasiswa(mahasiswa);
    return result != MahasiswaSaveToggleResult.failed;
  }

  Future<MahasiswaSaveToggleResult> toggleSavedMahasiswa(
    MahasiswaModel mahasiswa,
  ) async {
    final id = mahasiswa.id.toString();

    try {
      final users = await _localStorage.getSavedMahasiswaUsers();
      final isSaved = users.any((item) => item['id'] == id);

      if (isSaved) {
        users.removeWhere((item) => item['id'] == id);
        await _localStorage.saveMahasiswaUsers(_sortAndTrim(users));

        final selected = await _localStorage.getSelectedMahasiswa();
        if (selected['id'] == id) {
          await _localStorage.clearSelectedMahasiswa();
        }
        return MahasiswaSaveToggleResult.removed;
      }

      users.add({'id': id, 'name': mahasiswa.displayName, 'nim': mahasiswa.nim});
      await _localStorage.saveMahasiswaUsers(_sortAndTrim(users));
      await _localStorage.saveSelectedMahasiswa(mahasiswa);
      return MahasiswaSaveToggleResult.saved;
    } catch (_) {
      return MahasiswaSaveToggleResult.failed;
    }
  }

  Future<void> saveManyMahasiswa(List<MahasiswaModel> mahasiswaList) async {
    final users = await _localStorage.getSavedMahasiswaUsers();
    for (final mahasiswa in mahasiswaList) {
      final id = mahasiswa.id.toString();
      users.removeWhere((item) => item['id'] == id);
      users.add({'id': id, 'name': mahasiswa.displayName, 'nim': mahasiswa.nim});
    }
    await _localStorage.saveMahasiswaUsers(_sortAndTrim(users));
  }

  Future<List<Map<String, String>>> removeSavedByIds(List<int> ids) async {
    final users = await _localStorage.getSavedMahasiswaUsers();
    final idSet = ids.map((e) => e.toString()).toSet();
    final removed = users.where((item) => idSet.contains(item['id'])).toList();
    users.removeWhere((item) => idSet.contains(item['id']));
    await _localStorage.saveMahasiswaUsers(_sortAndTrim(users));

    final selected = await _localStorage.getSelectedMahasiswa();
    if (idSet.contains(selected['id'])) {
      await _localStorage.clearSelectedMahasiswa();
    }

    return removed;
  }

  Future<void> restoreRemoved(List<Map<String, String>> removed) async {
    final users = await _localStorage.getSavedMahasiswaUsers();
    for (final item in removed) {
      final id = item['id'] ?? '';
      users.removeWhere((u) => u['id'] == id);
      users.add({
        'id': id,
        'name': item['name'] ?? '',
        'nim': item['nim'] ?? '',
      });
    }
    await _localStorage.saveMahasiswaUsers(_sortAndTrim(users));
  }

  Future<Set<int>> getSavedIds() async {
    final users = await _localStorage.getSavedMahasiswaUsers();
    return users
        .map((item) => int.tryParse(item['id'] ?? ''))
        .whereType<int>()
        .toSet();
  }

  Future<int> getSavedCount() async {
    final users = await _localStorage.getSavedMahasiswaUsers();
    return users.length;
  }

  List<Map<String, String>> _sortAndTrim(List<Map<String, String>> users) {
    users.sort((a, b) {
      final aId = int.tryParse(a['id'] ?? '') ?? 0;
      final bId = int.tryParse(b['id'] ?? '') ?? 0;
      return aId.compareTo(bId);
    });

    if (users.length > _maxSavedMahasiswa) {
      return users.take(_maxSavedMahasiswa).toList();
    }
    return users;
  }
}

enum MahasiswaSaveToggleResult { saved, removed, failed }
