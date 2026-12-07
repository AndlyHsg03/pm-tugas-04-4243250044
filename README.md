# Tugas Rutin 4 — Sistem Parkir Kampus

## Identitas

- **Nama:** Andly Sofian Hasugian
- **NIM:** 4243250044
- **Kelas:** PSIK24C

## Deskripsi

Program console berbasis Dart ini memodelkan proses parkir kendaraan di area
FMIPA. Penggunaannya mencakup kendaraan motor, mobil, mobil member, dan truk.
Setiap jenis kendaraan memiliki tarif per jam; biaya dihitung berdasarkan lama
parkir dengan pembulatan ke jam berikutnya dan minimum satu jam. Mobil member
mendapat potongan 50%.

Kelas `Parkiran` mengelola kapasitas, kendaraan yang sedang terparkir, serta
akumulasi pendapatan. Proses kendaraan masuk dan keluar disimulasikan secara
asinkron dengan `Future.delayed`. Kejadian parkir dipublikasikan melalui
`Stream`, lalu ditampilkan sebagai log.

## Diagram Kelas

```mermaid
classDiagram
    class Kendaraan {
        <<abstract>>
        +String plat
        +DateTime waktuMasuk
        +String jenis*
        +int tarifPerJam*
        +biaya(DateTime keluar) int
    }
    class Motor
    class Mobil
    class Truk
    class Berlangganan {
        <<mixin>>
        +double diskon
        +biaya(DateTime keluar) int
    }
    class MobilMember
    class Parkiran {
        +int kapasitas
        -List~Kendaraan~ _terparkir
        -int _pendapatan
        +int sisa
        +int pendapatan
        +Stream~String~ kejadian
        +masuk(Kendaraan k) Future~void~
        +keluar(String plat) Future~int~
        +tutup() Future~void~
    }
    class ParkirPenuh {
        <<Exception>>
        +int kapasitas
    }
    class KendaraanTidakDitemukan {
        <<Exception>>
        +String plat
    }
    Kendaraan <|-- Motor
    Kendaraan <|-- Mobil
    Kendaraan <|-- Truk
    Mobil <|-- MobilMember
    Berlangganan <.. MobilMember : with
    Parkiran o-- Kendaraan
    Parkiran ..> ParkirPenuh : melempar
    Parkiran ..> KendaraanTidakDitemukan : melempar
```

## Contoh Keluaran

Berikut tangkapan layar hasil menjalankan program:

![Hasil menjalankan program parkir kampus](screenshot/keluaran.png)

## Cara Menjalankan

Pastikan Dart SDK sudah terpasang, lalu jalankan perintah berikut dari folder
proyek:

```bash
dart pub get
dart run bin/parkir_kampus.dart
dart test
```

## Konsep yang Digunakan

### Enkapsulasi

Daftar kendaraan `_terparkir` dan nilai `_pendapatan` di dalam `Parkiran`
merupakan data privat pada library Dart ini. Nilainya tidak diubah langsung
dari luar kelas: proses masuk dan keluar dikelola oleh method yang juga
memeriksa kapasitas serta keberadaan kendaraan. Informasi sisa tempat dan
pendapatan dapat dibaca melalui getter `sisa` dan `pendapatan`.

### Polimorfisme dan mixin

Daftar `List<Kendaraan>` di program utama dapat menyimpan beberapa turunan
`Kendaraan`, termasuk `Motor`, `Mobil`, `MobilMember`, dan `Truk`. Tarif
kendaraan ditentukan melalui implementasi masing-masing kelas. `MobilMember`
menggunakan mixin `Berlangganan`, yang mengubah perhitungan `biaya()` dengan
menerapkan diskon 50%.

### Proses asinkron dan stream

Method `masuk()` dan `keluar()` menunggu `Future.delayed` untuk menyimulasikan
waktu kerja palang. Setiap perubahan kondisi parkir dikirim sebagai event
melalui stream broadcast `kejadian`, yang dapat didengarkan untuk menampilkan
log. Karena event stream diproses secara asinkron, urutan log dapat berbeda
dari pemanggilan `print` biasa.

## Pernyataan Penggunaan AI

Saya menggunakan bantuan AI untuk menyusun dan merapikan dokumentasi README.
Implementasi program dan hasil yang dicantumkan perlu dicocokkan dengan kode
serta dijalankan kembali sebelum dikumpulkan.
