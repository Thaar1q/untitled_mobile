import 'dosen_model.dart';

class DosenData {
  static List<DosenModel> getDosen() {
    return [
      DosenModel(
        id: 1,
        nama: 'Dr. A',
        nidn: '0000000001',
        mataKuliah: 'A',
        email: 'a@kampus.ac.id',
      ), // DosenModel
      DosenModel(
        id: 2,
        nama: 'Dr. B',
        nidn: '0000000002',
        mataKuliah: 'B',
        email: 'b@kampus.ac.id',
      ), // DosenModel
      DosenModel(
        id: 3,
        nama: 'Mr. C',
        nidn: '0000000003',
        mataKuliah: 'C',
        email: 'c@kampus.ac.id',
      ), // DosenModel
      DosenModel(
        id: 4,
        nama: 'Prof. D',
        nidn: '0000000004',
        mataKuliah: 'D',
        email: 'd@kampus.ac.id',
      ), // DosenModel
    ];
  }
}
