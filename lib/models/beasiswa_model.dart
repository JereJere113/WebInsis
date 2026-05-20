class Beasiswa {
  final int? id;
  final String namaBeasiswa;
  final String deskripsi;
  final String persyaratan;
  final String tanggalBuka;
  final String tanggalTutup;
  final String pengajuanKe;
  final String formatSurat;
  final String createdAt;

  Beasiswa({
    this.id,
    required this.namaBeasiswa,
    required this.deskripsi,
    required this.persyaratan,
    required this.tanggalBuka,
    required this.tanggalTutup,
    required this.pengajuanKe,
    required this.formatSurat,
    required this.createdAt,
  });

  // Konversi Beasiswa -> Map (untuk disimpan ke database)
  Map<String, dynamic> toMap() {
    return {
      'nama_beasiswa': namaBeasiswa,
      'deskripsi': deskripsi,
      'persyaratan': persyaratan,
      'tanggal_buka': tanggalBuka,
      'tanggal_tutup': tanggalTutup,
      'pengajuan_ke': pengajuanKe,
      'format_surat': formatSurat,
      'created_at': createdAt,
    };
  }

  // Konversi Map -> Beasiswa (saat ambil data dari database)
  factory Beasiswa.fromMap(Map<String, dynamic> map) {
    return Beasiswa(
      id: map['id'],
      namaBeasiswa: map['nama_beasiswa'],
      deskripsi: map['deskripsi'],
      persyaratan: map['persyaratan'],
      tanggalBuka: map['tanggal_buka'],
      tanggalTutup: map['tanggal_tutup'],
      pengajuanKe: map['pengajuan_ke'],
      formatSurat: map['format_surat'],
      createdAt: map['created_at'],
    );
  }

  // Method tambahan: cek apakah beasiswa masih buka
  bool isBuka() {
    try {
      final now = DateTime.now();
      final tutup = DateTime.parse(tanggalTutup);
      return now.isBefore(tutup) || now.isAtSameMomentAs(tutup);
    } catch (e) {
      return false;
    }
  }

  // Method tambahan: status string
  String getStatus() {
    return isBuka() ? 'BUKA' : 'TUTUP';
  }
}
