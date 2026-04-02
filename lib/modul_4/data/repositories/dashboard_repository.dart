import '../models/dashboard_model.dart';
import '../../dosen/data/dosen_repository.dart';

class DashboardRepository {
  DashboardRepository({required DosenRepository dosenRepository})
    : _dosenRepository = dosenRepository;

  final DosenRepository _dosenRepository;

  Future<DashboardData> getDashboardData() async {
    await Future.delayed(const Duration(seconds: 1));
    final dosenCount = await _getDosenCountSafe();

    return DashboardData(
      userName: 'Admin D4TI',
      stats: [
        DashboardStats(
          title: 'Total Mahasiswa',
          value: '1,234',
          subtitle: 'Mahasiswa terdaftar',
          percentage: 8.5,
          isIncrease: true,
        ),
        DashboardStats(
          title: 'Mahasiswa Aktif',
          value: '1,180',
          subtitle: 'Sedang kuliah',
          percentage: 5.2,
          isIncrease: true,
        ),
        DashboardStats(
          title: 'Jumlah Dosen',
          value: dosenCount.toString(),
          subtitle: 'Dosen aktif',
          percentage: 2.1,
          isIncrease: false,
        ),
        DashboardStats(
          title: 'Tingkat Kelulusan',
          value: '94%',
          subtitle: 'Tahun ini',
          percentage: 3.5,
          isIncrease: true,
        ),
      ],
    );
  }

  Future<DashboardData> refreshDashboard() async => getDashboardData();

  Future<int> _getDosenCountSafe() async {
    try {
      return await _dosenRepository.getDosenCount();
    } catch (_) {
      return 0;
    }
  }
}
