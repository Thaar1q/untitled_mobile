class MahasiswaAktifModel {
  static const List<String> _activities = [
    'Pemrograman Mobile',
    'Praktikum Basis Data',
    'Workshop UI/UX',
    'Sistem Operasi',
    'Jaringan Komputer',
    'Kecerdasan Buatan',
  ];

  final int userId;
  final int id;
  final String title;
  final String body;

  const MahasiswaAktifModel({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  factory MahasiswaAktifModel.fromJson(Map<String, dynamic> json) {
    return MahasiswaAktifModel(
      userId: json['userId'] as int,
      id: json['id'] as int,
      title: json['title']?.toString() ?? '-',
      body: json['body']?.toString() ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'id': id,
      'title': title,
      'body': body,
    };
  }

  String get nim => '23${userId.toString().padLeft(2, '0')}${id.toString().padLeft(4, '0')}';

  String get displayName => 'Mahasiswa ${userId.toString().padLeft(2, '0')}';

  String get programStudy => 'D4 Teknik Informatika';

  int get semester => ((id + userId) % 8) + 1;

  String get activityTitle => _activities[id % _activities.length];

  String get activitySummary {
    final session = ((id - 1) % 14) + 1;
    return 'Sesi ke-$session • $programStudy • Semester $semester';
  }
}
