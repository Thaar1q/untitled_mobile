import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/dio_client.dart';
import '../../core/services/local_storage_service.dart';
import '../data/mahasiswa_data.dart';
import '../data/mahasiswa_model.dart';
import '../data/mahasiswa_repository.dart';

final mahasiswaDioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final mahasiswaLocalStorageServiceProvider = Provider<LocalStorageService>((
  ref,
) {
  return LocalStorageService();
});

final mahasiswaDataProvider = Provider<MahasiswaData>((ref) {
  final dioClient = ref.watch(mahasiswaDioClientProvider);
  return MahasiswaData(dioClient: dioClient);
});

final mahasiswaRepositoryProvider = Provider<MahasiswaRepository>((ref) {
  final remote = ref.watch(mahasiswaDataProvider);
  final local = ref.watch(mahasiswaLocalStorageServiceProvider);
  return MahasiswaRepository(remoteDataSource: remote, localStorage: local);
});

final savedMahasiswaUsersProvider = FutureProvider<List<Map<String, String>>>(
  (ref) async {
    final storage = ref.watch(mahasiswaLocalStorageServiceProvider);
    return storage.getSavedMahasiswaUsers();
  },
);

final savedMahasiswaCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(mahasiswaRepositoryProvider);
  return repository.getSavedCount();
});

final selectedMahasiswaProvider = FutureProvider<Map<String, String?>>((
  ref,
) async {
  final storage = ref.watch(mahasiswaLocalStorageServiceProvider);
  return storage.getSelectedMahasiswa();
});

enum MahasiswaFilterOption { all, saved }

final mahasiswaFilterProvider = StateProvider<MahasiswaFilterOption>((ref) {
  return MahasiswaFilterOption.all;
});

class MahasiswaViewState {
  const MahasiswaViewState({
    required this.mahasiswaList,
    required this.isFromCache,
    required this.lastSync,
  });

  final List<MahasiswaModel> mahasiswaList;
  final bool isFromCache;
  final DateTime? lastSync;

  MahasiswaViewState copyWith({
    List<MahasiswaModel>? mahasiswaList,
    bool? isFromCache,
    DateTime? lastSync,
  }) {
    return MahasiswaViewState(
      mahasiswaList: mahasiswaList ?? this.mahasiswaList,
      isFromCache: isFromCache ?? this.isFromCache,
      lastSync: lastSync ?? this.lastSync,
    );
  }
}

class MahasiswaNotifier extends StateNotifier<AsyncValue<MahasiswaViewState>> {
  MahasiswaNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadMahasiswa();
  }

  final MahasiswaRepository _repository;

  Future<void> loadMahasiswa() async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.getMahasiswa();
      state = AsyncValue.data(
        MahasiswaViewState(
          mahasiswaList: result.data,
          isFromCache: result.isFromCache,
          lastSync: result.lastSync,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> refreshMahasiswa() async {
    final previous = state.valueOrNull;
    try {
      final result = await _repository.getMahasiswa(forceRefresh: true);
      state = AsyncValue.data(
        MahasiswaViewState(
          mahasiswaList: result.data,
          isFromCache: result.isFromCache,
          lastSync: result.lastSync,
        ),
      );
      return true;
    } catch (error, stackTrace) {
      if (previous != null) {
        state = AsyncValue.data(previous.copyWith(isFromCache: true));
        return false;
      }

      state = AsyncValue.error(error, stackTrace);
      return false;
    }
  }

  Future<MahasiswaSaveToggleResult> toggleSavedMahasiswa(
    MahasiswaModel mahasiswa,
  ) {
    return _repository.toggleSavedMahasiswa(mahasiswa);
  }

  Future<void> saveManyMahasiswa(List<MahasiswaModel> mahasiswaList) {
    return _repository.saveManyMahasiswa(mahasiswaList);
  }

  Future<List<Map<String, String>>> removeSavedByIds(List<int> ids) {
    return _repository.removeSavedByIds(ids);
  }

  Future<void> restoreRemoved(List<Map<String, String>> removed) {
    return _repository.restoreRemoved(removed);
  }
}

final mahasiswaNotifierProvider = StateNotifierProvider.autoDispose<
    MahasiswaNotifier, AsyncValue<MahasiswaViewState>>((ref) {
  final repository = ref.watch(mahasiswaRepositoryProvider);
  return MahasiswaNotifier(repository);
});