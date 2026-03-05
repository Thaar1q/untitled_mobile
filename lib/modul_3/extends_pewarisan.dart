import 'dart:io';

class Mahasiswa {
  String? nama;
  int? nim;
  String? jurusan;

  Mahasiswa({this.nama, this.nim, this.jurusan});

  void tampilkanData() {
    print("Nama    : ${nama ?? 'Belum diisi'}");
    print("NIM     : ${nim ?? 'Belum diisi'}");
    print("Jurusan : ${jurusan ?? 'Belum diisi'}");
  }
}

// ---- MahasiswaAktif ----

class MahasiswaAktif extends Mahasiswa {
  int? semester;
  String? statusAktif;

  MahasiswaAktif({
    super.nama,
    super.nim,
    super.jurusan,
    this.semester,
    this.statusAktif,
  });

  @override
  void tampilkanData() {
    super.tampilkanData();
    print("Semester    : ${semester ?? 'Belum diisi'}");
    print("Status Aktif: ${statusAktif ?? 'Belum diisi'}");
  }
}

// ---- MahasiswaAlumni ----

class MahasiswaAlumni extends Mahasiswa {
  int? tahunLulus;
  double? ipkAkhir;

  MahasiswaAlumni({
    super.nama,
    super.nim,
    super.jurusan,
    this.tahunLulus,
    this.ipkAkhir,
  });

  @override
  void tampilkanData() {
    super.tampilkanData();
    print("Tahun Lulus : ${tahunLulus ?? 'Belum diisi'}");
    print("IPK Akhir   : ${ipkAkhir?.toStringAsFixed(2) ?? 'Belum diisi'}");
  }
}

void main() {
  print("=== Mahasiswa Aktif ===");
  MahasiswaAktif aktif = MahasiswaAktif(
    nama: "Thaariq",
    nim: 434241049,
    jurusan: "D4 Teknik Informatika",
    semester: 4,
    statusAktif: "Aktif",
  );
  aktif.tampilkanData();

  print("");

  print("=== Mahasiswa Alumni ===");
  MahasiswaAlumni alumni = MahasiswaAlumni(
    nama: "Budi Santoso",
    nim: 434238001,
    jurusan: "D4 Teknik Informatika",
    tahunLulus: 2024,
    ipkAkhir: 3.85,
  );
  alumni.tampilkanData();
}
