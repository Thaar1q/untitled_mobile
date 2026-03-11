import 'mahasiswa_model.dart';

class MahasiswaData {
  static List<MahasiswaModel> getMahasiswa() {
    return [
      MahasiswaModel(
        id: 1,
        nama: 'Aa',
        nim: '000000001',
        prodi: 'D4 Teknik Informatika',
        semester: 4,
        email: 'Aa@student.ac.id',
      ), // MahasiswaModel
      MahasiswaModel(
        id: 2,
        nama: 'Bb',
        nim: '000000002',
        prodi: 'D4 Teknik Informatika',
        semester: 4,
        email: 'Bb@student.ac.id',
      ), // MahasiswaModel
      MahasiswaModel(
        id: 3,
        nama: 'Cc',
        nim: '000000003',
        prodi: 'D4 Teknik Informatika',
        semester: 2,
        email: 'Cc@student.ac.id',
      ), // MahasiswaModel
      MahasiswaModel(
        id: 4,
        nama: 'Dd',
        nim: '000000004',
        prodi: 'D4 Teknik Informatika',
        semester: 6,
        email: 'Dd@student.ac.id',
      ), // MahasiswaModel
    ];
  }
}
