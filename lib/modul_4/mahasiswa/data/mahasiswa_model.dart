class MahasiswaModel {
  static const List<String> _firstNames = [
    'Ahmad',
    'Budi',
    'Citra',
    'Dewi',
    'Eko',
    'Fajar',
    'Gita',
    'Hana',
    'Indra',
    'Joko',
  ];

  static const List<String> _lastNames = [
    'Pratama',
    'Saputra',
    'Wijaya',
    'Nugroho',
    'Permata',
    'Ramadhan',
    'Lestari',
    'Santoso',
    'Kurniawan',
    'Utami',
  ];

  final int postId;
  final int id;
  final String name;
  final String email;
  final String body;

  const MahasiswaModel({
    required this.postId,
    required this.id,
    required this.name,
    required this.email,
    required this.body,
  });

  factory MahasiswaModel.fromJson(Map<String, dynamic> json) {
    return MahasiswaModel(
      postId: json['postId'] as int,
      id: json['id'] as int,
      name: json['name']?.toString() ?? '-',
      email: json['email']?.toString() ?? '-',
      body: json['body']?.toString() ?? '-',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'postId': postId,
      'id': id,
      'name': name,
      'email': email,
      'body': body,
    };
  }

  String get displayName {
    final first = _firstNames[id % _firstNames.length];
    final last = _lastNames[postId % _lastNames.length];
    return '$first $last';
  }

  String get nim => '23${postId.toString().padLeft(2, '0')}${id.toString().padLeft(4, '0')}';

  int get semester => (id % 8) + 1;

  String get programStudy => 'D4 Teknik Informatika';

  String get campusEmail {
    final local = displayName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(RegExp(r'\s+'), '.');
    return '$local@student.kampus.ac.id';
  }

  String get statusNote {
    const kelas = ['A', 'B', 'C'];
    return 'Aktif semester $semester • Kelas ${kelas[id % kelas.length]}';
  }
}
