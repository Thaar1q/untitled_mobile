import '../../core/services/local_storage_service.dart';
import 'mahasiswa_aktif_model.dart';

class MahasiswaAktifRepository {
  static const int _maxSaved = 25;

  MahasiswaAktifRepository({required LocalStorageService localStorage})
    : _localStorage = localStorage;

  final LocalStorageService _localStorage;

  Future<MahasiswaAktifSaveToggleResult> toggleSaved(
    MahasiswaAktifModel mahasiswa,
  ) async {
    final id = mahasiswa.id.toString();

    try {
      final users = await _localStorage.getSavedMahasiswaAktifUsers();
      final isSaved = users.any((item) => item['id'] == id);

      if (isSaved) {
        users.removeWhere((item) => item['id'] == id);
        await _localStorage.saveMahasiswaAktifUsers(_sortAndTrim(users));
        return MahasiswaAktifSaveToggleResult.removed;
      }

      users.add({
        'id': id,
        'name': mahasiswa.displayName,
        'nim': mahasiswa.nim,
      });
      await _localStorage.saveMahasiswaAktifUsers(_sortAndTrim(users));
      return MahasiswaAktifSaveToggleResult.saved;
    } catch (_) {
      return MahasiswaAktifSaveToggleResult.failed;
    }
  }

  Future<void> saveMany(List<MahasiswaAktifModel> mahasiswaList) async {
    final users = await _localStorage.getSavedMahasiswaAktifUsers();
    for (final mahasiswa in mahasiswaList) {
      final id = mahasiswa.id.toString();
      users.removeWhere((item) => item['id'] == id);
      users.add({
        'id': id,
        'name': mahasiswa.displayName,
        'nim': mahasiswa.nim,
      });
    }
    await _localStorage.saveMahasiswaAktifUsers(_sortAndTrim(users));
  }

  Future<List<Map<String, String>>> removeSavedByIds(List<int> ids) async {
    final users = await _localStorage.getSavedMahasiswaAktifUsers();
    final idSet = ids.map((e) => e.toString()).toSet();
    final removed = users.where((item) => idSet.contains(item['id'])).toList();
    users.removeWhere((item) => idSet.contains(item['id']));
    await _localStorage.saveMahasiswaAktifUsers(_sortAndTrim(users));
    return removed;
  }

  Future<void> restoreRemoved(List<Map<String, String>> removed) async {
    final users = await _localStorage.getSavedMahasiswaAktifUsers();
    for (final item in removed) {
      final id = item['id'] ?? '';
      users.removeWhere((u) => u['id'] == id);
      users.add({
        'id': id,
        'name': item['name'] ?? '',
        'nim': item['nim'] ?? '',
      });
    }
    await _localStorage.saveMahasiswaAktifUsers(_sortAndTrim(users));
  }

  Future<Set<int>> getSavedIds() async {
    final users = await _localStorage.getSavedMahasiswaAktifUsers();
    return users
        .map((item) => int.tryParse(item['id'] ?? ''))
        .whereType<int>()
        .toSet();
  }

  Future<int> getSavedCount() async {
    final users = await _localStorage.getSavedMahasiswaAktifUsers();
    return users.length;
  }

  List<Map<String, String>> _sortAndTrim(List<Map<String, String>> users) {
    users.sort((a, b) {
      final aId = int.tryParse(a['id'] ?? '') ?? 0;
      final bId = int.tryParse(b['id'] ?? '') ?? 0;
      return aId.compareTo(bId);
    });

    if (users.length > _maxSaved) {
      return users.take(_maxSaved).toList();
    }
    return users;
  }
}

enum MahasiswaAktifSaveToggleResult { saved, removed, failed }
