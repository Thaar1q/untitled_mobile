import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/dio_client.dart';
import '../../core/services/local_storage_service.dart';
import '../data/dosen_data.dart';
import '../data/dosen_model.dart';
import '../data/dosen_repository.dart';

final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

final localStorageServiceProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final dosenDataProvider = Provider<DosenData>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return DosenData(dioClient: dioClient);
});

final dosenRepositoryProvider = Provider<DosenRepository>((ref) {
  final remote = ref.watch(dosenDataProvider);
  final local = ref.watch(localStorageServiceProvider);
  return DosenRepository(remoteDataSource: remote, localStorage: local);
});

final savedUsersProvider = FutureProvider<List<Map<String, String>>>((
  ref,
) async {
  final storage = ref.watch(localStorageServiceProvider);
  return storage.getSavedUsers();
});

final savedDosenCountProvider = FutureProvider<int>((ref) async {
  final repository = ref.watch(dosenRepositoryProvider);
  return repository.getSavedCount();
});

final savedUserProvider = FutureProvider<Map<String, String?>>((ref) async {
  final storage = ref.watch(localStorageServiceProvider);
  return storage.getSavedUser();
});

enum DosenFilterOption { all, saved }

final dosenFilterProvider = StateProvider<DosenFilterOption>((ref) {
  return DosenFilterOption.all;
});

class DosenViewState {
  const DosenViewState({
    required this.dosenList,
    required this.isFromCache,
    required this.lastSync,
  });

  final List<DosenModel> dosenList;
  final bool isFromCache;
  final DateTime? lastSync;

  DosenViewState copyWith({
    List<DosenModel>? dosenList,
    bool? isFromCache,
    DateTime? lastSync,
  }) {
    return DosenViewState(
      dosenList: dosenList ?? this.dosenList,
      isFromCache: isFromCache ?? this.isFromCache,
      lastSync: lastSync ?? this.lastSync,
    );
  }
}

class DosenNotifier extends StateNotifier<AsyncValue<DosenViewState>> {
  DosenNotifier(this._repository) : super(const AsyncValue.loading()) {
    loadDosen();
  }

  final DosenRepository _repository;

  Future<void> loadDosen() async {
    state = const AsyncValue.loading();
    try {
      final result = await _repository.getDosen();
      state = AsyncValue.data(
        DosenViewState(
          dosenList: result.data,
          isFromCache: result.isFromCache,
          lastSync: result.lastSync,
        ),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> refreshDosen() async {
    final previous = state.valueOrNull;
    try {
      final result = await _repository.getDosen(forceRefresh: true);
      state = AsyncValue.data(
        DosenViewState(
          dosenList: result.data,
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

  Future<DosenSaveToggleResult> toggleSavedDosen(DosenModel dosen) {
    return _repository.toggleSavedDosen(dosen);
  }

  Future<void> saveManyDosen(List<DosenModel> dosenList) {
    return _repository.saveManyDosen(dosenList);
  }

  Future<List<Map<String, String>>> removeSavedByIds(List<int> ids) {
    return _repository.removeSavedByIds(ids);
  }

  Future<void> restoreRemoved(List<Map<String, String>> removed) {
    return _repository.restoreRemoved(removed);
  }
}

final dosenNotifierProvider =
    StateNotifierProvider.autoDispose<
      DosenNotifier,
      AsyncValue<DosenViewState>
    >((ref) {
      final repository = ref.watch(dosenRepositoryProvider);
      return DosenNotifier(repository);
    });
