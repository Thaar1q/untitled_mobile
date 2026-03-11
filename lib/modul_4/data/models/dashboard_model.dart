class DashboardStats {
  final String title;
  final String value;
  final String subtitle;
  final double percentage;
  final bool isIncrease;

  DashboardStats({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.percentage,
    required this.isIncrease,
  });
}

class DashboardData {
  final List<DashboardStats> stats;
  final String userName;

  DashboardData({required this.stats, required this.userName});

  DashboardData copyWith({List<DashboardStats>? stats, String? userName}) {
    return DashboardData(
      stats: stats ?? this.stats,
      userName: userName ?? this.userName,
    );
  }
}
