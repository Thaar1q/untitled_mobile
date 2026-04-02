import '../../core/services/local_storage_service.dart';
import 'dosen_data.dart';
import 'dosen_model.dart';

class DosenFetchResult {
  const DosenFetchResult({
    required this.data,
    required this.isFromCache,
    required this.lastSync,
  });

  final List<DosenModel> data;
  final bool isFromCache;
  final DateTime? lastSync;
}

class DosenRepository {
  static const int _maxSavedUsers = 25;

  DosenRepository({
    required DosenData remoteDataSource,
    required LocalStorageService localStorage,
  }) : _remoteDataSource = remoteDataSource,
       _localStorage = localStorage;

  final DosenData _remoteDataSource;
  final LocalStorageService _localStorage;

  Future<DosenFetchResult> getDosen({bool forceRefresh = false}) async {
    final cached = await _localStorage.getDosenCache();
    if (!forceRefresh && cached.isNotEmpty) {
      return _resolveFetchWithFallback(cached);
    }

    return _resolveFetchWithFallback(cached);
  }

  Future<DosenFetchResult> _resolveFetchWithFallback(
    List<DosenModel> cached,
  ) async {
    try {
      final fresh = await _remoteDataSource.getDosen();
      await _localStorage.saveDosenCache(fresh);
      return DosenFetchResult(
        data: fresh,
        isFromCache: false,
        lastSync: await _localStorage.getDosenLastSync(),
      );
    } catch (error) {
      if (cached.isNotEmpty) {
        return DosenFetchResult(
          data: cached,
          isFromCache: true,
          lastSync: await _localStorage.getDosenLastSync(),
        );
      }
      rethrow;
    }
  }

  Future<int> getDosenCount() async {
    final cached = await _localStorage.getDosenCache();
    if (cached.isNotEmpty) {
      return cached.length;
    }

    final result = await getDosen(forceRefresh: true);
    return result.data.length;
  }

  Future<bool> saveSelectedDosen(DosenModel dosen) async {
    final result = await toggleSavedDosen(dosen);
    return result != DosenSaveToggleResult.failed;
  }

  Future<DosenSaveToggleResult> toggleSavedDosen(DosenModel dosen) async {
    final userId = dosen.id.toString();
    final username = dosen.handle;
    final token = 'local_dosen_$userId';

    try {
      final users = await _localStorage.getSavedUsers();
      final isSaved = users.any((item) => item['userId'] == userId);

      if (isSaved) {
        users.removeWhere((item) => item['userId'] == userId);
        await _localStorage.saveUsers(_sortAndTrim(users));

        final selected = await _localStorage.getSavedUser();
        if (selected['userId'] == userId) {
          await _localStorage.clearSelectedUser();
        }
        return DosenSaveToggleResult.removed;
      }

      users.add({'userId': userId, 'username': username, 'token': token});
      await _localStorage.saveUsers(_sortAndTrim(users));
      await _localStorage.saveSelectedUser(
        userId: userId,
        username: username,
        token: token,
      );
      return DosenSaveToggleResult.saved;
    } catch (_) {
      return DosenSaveToggleResult.failed;
    }
  }

  Future<void> saveManyDosen(List<DosenModel> dosenList) async {
    final users = await _localStorage.getSavedUsers();
    for (final dosen in dosenList) {
      final userId = dosen.id.toString();
      users.removeWhere((item) => item['userId'] == userId);
      users.add({
        'userId': userId,
        'username': dosen.handle,
        'token': 'local_dosen_$userId',
      });
    }
    await _localStorage.saveUsers(_sortAndTrim(users));
  }

  Future<List<Map<String, String>>> removeSavedByIds(List<int> ids) async {
    final users = await _localStorage.getSavedUsers();
    final idSet = ids.map((e) => e.toString()).toSet();
    final removed = users.where((item) => idSet.contains(item['userId'])).toList();
    users.removeWhere((item) => idSet.contains(item['userId']));
    await _localStorage.saveUsers(_sortAndTrim(users));

    final selected = await _localStorage.getSavedUser();
    if (idSet.contains(selected['userId'])) {
      await _localStorage.clearSelectedUser();
    }

    return removed;
  }

  Future<void> restoreRemoved(List<Map<String, String>> removed) async {
    final users = await _localStorage.getSavedUsers();
    for (final item in removed) {
      final id = item['userId'] ?? '';
      users.removeWhere((u) => u['userId'] == id);
      users.add({
        'userId': id,
        'username': item['username'] ?? '',
        'token': item['token'] ?? 'local_dosen_$id',
      });
    }
    await _localStorage.saveUsers(_sortAndTrim(users));
  }

  Future<Set<int>> getSavedIds() async {
    final users = await _localStorage.getSavedUsers();
    return users
        .map((item) => int.tryParse(item['userId'] ?? ''))
        .whereType<int>()
        .toSet();
  }

  Future<int> getSavedCount() async {
    final users = await _localStorage.getSavedUsers();
    return users.length;
  }

  List<Map<String, String>> _sortAndTrim(List<Map<String, String>> users) {
    users.sort((a, b) {
      final aId = int.tryParse(a['userId'] ?? '') ?? 0;
      final bId = int.tryParse(b['userId'] ?? '') ?? 0;
      return aId.compareTo(bId);
    });

    if (users.length > _maxSavedUsers) {
      return users.take(_maxSavedUsers).toList();
    }
    return users;
  }
}

enum DosenSaveToggleResult { saved, removed, failed }
