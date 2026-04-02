import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/local_storage_service.dart';
import '../data/mahasiswa_aktif_data.dart';
import '../data/mahasiswa_aktif_model.dart';
import '../data/mahasiswa_aktif_repository.dart';

final mahasiswaAktifLocalStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService();
});

final mahasiswaAktifRepositoryProvider = Provider<MahasiswaAktifRepository>((
  ref,
) {
  return MahasiswaAktifRepository(
    localStorage: ref.watch(mahasiswaAktifLocalStorageProvider),
  );
});

final mahasiswaAktifFilterProvider = StateProvider<MahasiswaAktifFilterOption>((
  ref,
) {
  return MahasiswaAktifFilterOption.all;
});

enum MahasiswaAktifFilterOption { all, saved }

class MahasiswaAktifViewState {
  const MahasiswaAktifViewState({
    required this.list,
    required this.isFromCache,
  });

  final List<MahasiswaAktifModel> list;
  final bool isFromCache;

  MahasiswaAktifViewState copyWith({
    List<MahasiswaAktifModel>? list,
    bool? isFromCache,
  }) {
    return MahasiswaAktifViewState(
      list: list ?? this.list,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }
}

class MahasiswaAktifNotifier
    extends StateNotifier<AsyncValue<MahasiswaAktifViewState>> {
  MahasiswaAktifNotifier(this._repository) : super(const AsyncValue.loading()) {
    load();
  }

  final MahasiswaAktifRepository _repository;

  Future<void> load() async {
    state = const AsyncValue.loading();
    try {
      final list = await MahasiswaAktifData.getMahasiswaAktif(useDio: true);
      state = AsyncValue.data(
        MahasiswaAktifViewState(list: list, isFromCache: false),
      );
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<bool> refresh() async {
    final previous = state.valueOrNull;
    try {
      final list = await MahasiswaAktifData.getMahasiswaAktif(useDio: true);
      state = AsyncValue.data(
        MahasiswaAktifViewState(list: list, isFromCache: false),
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

  Future<MahasiswaAktifSaveToggleResult> toggleSaved(
    MahasiswaAktifModel mahasiswa,
  ) {
    return _repository.toggleSaved(mahasiswa);
  }

  Future<void> saveMany(List<MahasiswaAktifModel> mahasiswaList) {
    return _repository.saveMany(mahasiswaList);
  }

  Future<List<Map<String, String>>> removeSavedByIds(List<int> ids) {
    return _repository.removeSavedByIds(ids);
  }

  Future<void> restoreRemoved(List<Map<String, String>> removed) {
    return _repository.restoreRemoved(removed);
  }

  Future<Set<int>> getSavedIds() {
    return _repository.getSavedIds();
  }
}

final savedMahasiswaAktifUsersProvider =
    FutureProvider<List<Map<String, String>>>((ref) async {
      final storage = ref.watch(mahasiswaAktifLocalStorageProvider);
      return storage.getSavedMahasiswaAktifUsers();
    });

final mahasiswaAktifNotifierProvider =
    StateNotifierProvider.autoDispose<
      MahasiswaAktifNotifier,
      AsyncValue<MahasiswaAktifViewState>
    >((ref) {
      return MahasiswaAktifNotifier(
        ref.watch(mahasiswaAktifRepositoryProvider),
      );
    });
