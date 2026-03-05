import 'dart:io';

// ---- Base Class ----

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

// ---- Mixins ----

mixin HasEmail {
  String? email;

  void tampilkanEmail() {
    print("Email   : ${email ?? 'Belum diisi'}");
  }
}

mixin HasNomorTelepon {
  String? nomorTelepon;

  void tampilkanNomorTelepon() {
    print("No. Telp: ${nomorTelepon ?? 'Belum diisi'}");
  }
}

mixin HasAlamat {
  String? alamat;

  void tampilkanAlamat() {
    print("Alamat  : ${alamat ?? 'Belum diisi'}");
  }
}

// ---- Dosen (extends Mahasiswa + all 3 mixins) ----

class Dosen extends Mahasiswa with HasEmail, HasNomorTelepon, HasAlamat {
  String? mataKuliah;

  Dosen({
    super.nama,
    super.nim,
    super.jurusan,
    this.mataKuliah,
    String? email,
    String? nomorTelepon,
    String? alamat,
  }) {
    this.email = email;
    this.nomorTelepon = nomorTelepon;
    this.alamat = alamat;
  }

  @override
  void tampilkanData() {
    super.tampilkanData();
    print("Mata Kuliah: ${mataKuliah ?? 'Belum diisi'}");
    tampilkanEmail();
    tampilkanNomorTelepon();
    tampilkanAlamat();
  }
}

// ---- Fakultas (extends Mahasiswa + all 3 mixins) ----

class Fakultas extends Mahasiswa with HasEmail, HasNomorTelepon, HasAlamat {
  String? namaFakultas;

  Fakultas({
    super.nama,
    super.nim,
    super.jurusan,
    this.namaFakultas,
    String? email,
    String? nomorTelepon,
    String? alamat,
  }) {
    this.email = email;
    this.nomorTelepon = nomorTelepon;
    this.alamat = alamat;
  }

  @override
  void tampilkanData() {
    super.tampilkanData();
    print("Fakultas: ${namaFakultas ?? 'Belum diisi'}");
    tampilkanEmail();
    tampilkanNomorTelepon();
    tampilkanAlamat();
  }
}

void main() {
  print("=== Dosen ===");
  Dosen dosen = Dosen(
    nama: "Dr. Budi Santoso",
    nim: 111111111111111111,
    jurusan: "D4 Teknik Informatika",
    mataKuliah: "Aplikasi Mobile",
    email: "budi.santoso@unair.ac.id",
    nomorTelepon: "081234567890",
    alamat: "Jl. Airlangga No. 4, Surabaya",
  );
  dosen.tampilkanData();

  print("");

  print("=== Fakultas ===");
  Fakultas fakultas = Fakultas(
    nama: "Fakultas Vokasi",
    jurusan: "D4 Teknik Informatika",
    namaFakultas: "Fakultas Vokasi Universitas Airlangga",
    email: "vokasi@unair.ac.id",
    nomorTelepon: "031-5922733",
    alamat: "Kampus C UNAIR, Surabaya",
  );
  fakultas.tampilkanData();
}
