import '../../mahasiswa/data/mahasiswa_model.dart';
import '../../mahasiswa/data/mahasiswa_data.dart';

class MahasiswaAktifData {
  static List<MahasiswaModel> getMahasiswaAktif() {
    return MahasiswaData.getMahasiswa()
        .where((m) => m.semester <= 8)
        .toList();
  }
}
