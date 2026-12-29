# PinkTask

Aplikasi daftar tugas (to-do list) berbasis Flutter dengan backend Node.js + Express + MySQL.

## Fitur

- Login, registrasi, dan keluar akun.
- Tambah, edit, detail, dan hapus tugas.
- Waktu mulai dan waktu selesai tugas (format 24 jam, HH:mm).
- Tiga status tugas: Belum Dikerjakan, Sedang Dikerjakan, dan Selesai.
- Filter tugas berdasarkan status serta pencarian judul/deskripsi.
- Dialog konfirmasi untuk hapus tugas, ubah status, dan keluar akun.
- Notifikasi berhasil/gagal dalam Bahasa Indonesia.

## Menjalankan Backend

Backend berada di folder `../todolist-backend`.

```bash
cd ../todolist-backend
npm install
npm run migrate   # aman dijalankan berulang, tidak menghapus data
npm start
```

Swagger UI: `http://localhost:3000/api-docs`

## Menjalankan Flutter

```bash
flutter pub get
flutter run
```

Alamat API diatur di `lib/config/api_config.dart`:

- Emulator Android: `http://10.0.2.2:3000`
- HP fisik: ganti dengan IP lokal komputer, misalnya `http://192.168.18.120:3000`

## Pengujian

```bash
flutter test
flutter analyze
```

Uji asap API (jalankan backend terlebih dahulu):

```bash
cd ../todolist-backend
npm run test:api
```
