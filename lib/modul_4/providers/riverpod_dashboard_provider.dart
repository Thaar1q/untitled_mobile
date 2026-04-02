import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dosen/providers/dosen_provider.dart';
import '../core/services/app_preferences.dart';
import '../data/models/dashboard_model.dart';
import '../data/repositories/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) =>
      DashboardRepository(dosenRepository: ref.watch(dosenRepositoryProvider)),
);

class DashboardNotifier extends StateNotifier<AsyncValue<DashboardData>> {
  final DashboardRepository _repository;

  DashboardNotifier(this._repository) : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      state = AsyncValue.data(await _repository.getDashboardData());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      state = AsyncValue.data(await _repository.refreshDashboard());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
}

final dashboardNotifierProvider =
    StateNotifierProvider<DashboardNotifier, AsyncValue<DashboardData>>((ref) {
      return DashboardNotifier(ref.watch(dashboardRepositoryProvider));
    });

final selectedStatIndexProvider = StateProvider<int>((ref) => 0);

class ThemeModeNotifier extends StateNotifier<bool> {
  ThemeModeNotifier() : super(true) {
    _loadSavedTheme();
  }

  Future<void> _loadSavedTheme() async {
    final saved = await AppPreferences.getThemeIsDark();
    if (saved != null) {
      state = saved;
    }
  }

  Future<void> toggleTheme() async {
    final nextValue = !state;
    state = nextValue;
    await AppPreferences.setThemeIsDark(nextValue);
  }
}

/// true = dark, false = light
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, bool>(
  (ref) => ThemeModeNotifier(),
);
