# Patungan — Bagi Tagihan Bareng Teman

Aplikasi Flutter (offline, SQLite) untuk mencatat pengeluaran bersama — trip, kos,
nongkrong, arisan — lalu menghitung otomatis **siapa harus transfer ke siapa**
dengan jumlah transfer sesedikit mungkin.

## Fitur
- **Grup** dengan emoji dan daftar anggota (anggota yang sudah tercatat di transaksi dikunci).
- **3 cara bagi**: Rata, Nominal per orang, atau Porsi (mis. yang pesan 2 porsi bayar 2×).
  Pembulatan rupiah selalu pas dengan total.
- **Penyelesaian utang otomatis**: saldo bersih tiap orang diubah jadi maksimal n−1 transfer.
- **Tandai lunas** satu ketukan (bisa diurungkan), atau catat pembayaran bebas.
- **Saldo tiap orang** dengan batang plus/minus, dan rincian **habis buat apa** per kategori.
- **Riwayat** per hari; ketuk catatan untuk lihat rincian, ubah, atau hapus.
- **Salin ringkasan** siap tempel di WhatsApp.
- Mode terang (default) & gelap, bahasa Indonesia, format Rupiah.

## Struktur
- `lib/engine/ledger.dart` — logika inti: pembagian, saldo, penyelesaian transfer.
- `lib/data/` — skema SQLite, repository, data contoh.
- `lib/features/` — layar beranda, grup (riwayat & saldo), form pengeluaran.

## Menjalankan
```
flutter pub get
flutter run          # Android / Windows / Chrome
flutter test
```
