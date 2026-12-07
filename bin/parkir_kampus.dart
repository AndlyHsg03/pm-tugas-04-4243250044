import 'dart:async';

// ===================== Model kendaraan =====================

/// Kerangka semua kendaraan. Tidak dapat dibuat objeknya langsung.
abstract class Kendaraan {
  final String plat;
  final DateTime waktuMasuk;

  Kendaraan(this.plat, this.waktuMasuk);

  /// Getter abstrak: wajib diisi oleh setiap subclass.
  String get jenis;
  int get tarifPerJam;

  /// Biaya parkir: dibulatkan ke atas per jam, minimal 1 jam.
  int biaya(DateTime keluar) {
    final menit = keluar.difference(waktuMasuk).inMinutes;
    final jam = (menit / 60).ceil();
    return (jam < 1 ? 1 : jam) * tarifPerJam;
  }
}

class Motor extends Kendaraan {
  Motor(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Motor';

  @override
  int get tarifPerJam => 2000;
}

class Mobil extends Kendaraan {
  Mobil(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Mobil';

  @override
  int get tarifPerJam => 5000;
}

class Truk extends Kendaraan {
  Truk(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Truk';

  @override
  int get tarifPerJam => 10000;
}

/// Mixin: menambahkan perilaku "member" (diskon 50%) ke kelas kendaraan.
mixin Berlangganan on Kendaraan {
  static const double diskon = 0.5;

  @override
  int biaya(DateTime keluar) => (super.biaya(keluar) * diskon).round();
}

class MobilMember extends Mobil with Berlangganan {
  MobilMember(super.plat, super.waktuMasuk);

  @override
  String get jenis => 'Mobil (member)';
}

// ===================== Exception kustom =====================

class ParkirPenuh implements Exception {
  final int kapasitas;

  ParkirPenuh(this.kapasitas);

  @override
  String toString() => 'Parkiran penuh (kapasitas $kapasitas)';
}

class KendaraanTidakDitemukan implements Exception {
  final String plat;

  KendaraanTidakDitemukan(this.plat);

  @override
  String toString() => 'Kendaraan $plat tidak ada di parkiran';
}

// ===================== Layanan parkir =====================

class Parkiran {
  final int kapasitas;

  // Data privat: hanya diubah lewat method masuk() dan keluar().
  final List<Kendaraan> _terparkir = [];
  int _pendapatan = 0;

  // Sumber event; broadcast agar bisa didengarkan banyak listener.
  final StreamController<String> _kejadian =
      StreamController<String>.broadcast();

  static const Duration _palang = Duration(milliseconds: 300);

  Parkiran(this.kapasitas);

  Stream<String> get kejadian => _kejadian.stream;
  int get sisa => kapasitas - _terparkir.length;
  int get pendapatan => _pendapatan;

  /// Kendaraan masuk. Melempar [ParkirPenuh] bila kapasitas habis.
  Future<void> masuk(Kendaraan k) async {
    await Future.delayed(_palang); // simulasi palang otomatis terbuka
    if (sisa <= 0) throw ParkirPenuh(kapasitas);
    _terparkir.add(k);
    _kejadian.add('MASUK ${k.jenis} ${k.plat} (sisa $sisa)');
  }

  /// Kendaraan keluar dan membayar. Mengembalikan biaya parkir.
  Future<int> keluar(String plat, {DateTime? waktu}) async {
    await Future.delayed(_palang);
    final k = _terparkir.where((x) => x.plat == plat).firstOrNull;
    if (k == null) throw KendaraanTidakDitemukan(plat);

    final biaya = k.biaya(waktu ?? DateTime.now());
    _terparkir.remove(k);
    _pendapatan += biaya;
    _kejadian.add('KELUAR ${k.jenis} ${k.plat} bayar Rp$biaya');
    return biaya;
  }

  Future<void> tutup() => _kejadian.close();
}

// ===================== Program utama =====================

Future<void> main() async {
  final parkiran = Parkiran(3);

  // Layar pos jaga: mendengarkan setiap kejadian dari Stream.
  parkiran.kejadian.listen(print);

  // Waktu simulasi agar hasilnya dapat diprediksi.
  final awal = DateTime(2026, 11, 30, 8, 0);

  // Polimorfisme: satu List berisi berbagai jenis kendaraan.
  final List<Kendaraan> datang = [
    Motor('BK 1234 AB', awal),
    Mobil('BK 88 UN', awal),
    MobilMember('BK 7 MIPA', awal),
    Truk('BK 9 XY', awal), // akan ditolak karena parkiran penuh
  ];

  print('Tarif dasar per jam:');
  for (final k in datang) {
    print('  ${k.jenis.padRight(15)} Rp${k.tarifPerJam}');
  }
  print('');

  final List<Kendaraan> berhasilMasuk = [];
  for (final k in datang) {
    try {
      await parkiran.masuk(k);
      berhasilMasuk.add(k);
    } on ParkirPenuh catch (e) {
      print('Ditolak: $e');
    }
  }

  // Semua kendaraan keluar setelah 3 jam.
  final keluarPada = awal.add(const Duration(hours: 3));
  for (final k in berhasilMasuk) {
    await parkiran.keluar(k.plat, waktu: keluarPada);
  }

  // Percobaan keluar untuk kendaraan yang tidak ada.
  try {
    await parkiran.keluar('B 0000 ZZ', waktu: keluarPada);
  } on KendaraanTidakDitemukan catch (e) {
    print('Ditolak: $e');
  }

  print('Pendapatan: Rp${parkiran.pendapatan}');
  await parkiran.tutup();
}