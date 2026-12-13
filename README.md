# Cafind Mobile

Flutter application for finding cafes in Malang. Built for PBL Semester 5, Group 2.

## Current features

- Onboarding and Google sign-in with Firebase Authentication.
- Home, cafe details, map, and search screens.
- Profile, saved cafes, review, and settings screens.
- Shared cafe cards, ratings, review chips, and busy-time indicators.
- Theme and language settings with Riverpod.

The app is still in development. Some screens use sample data while backend integration is being completed.

## Project structure

```text
android/                  Android app and Firebase configuration
ios/                      iOS app configuration
lib/
  main.dart               App entry point
  firebase_options.dart   Firebase platform options
  core/
    constants/            Colors, theme, and endpoint constants
    localization/         App text and language helpers
    router/               Navigation and authentication redirects
    utils/                Shared helpers
  data/models/            Cafe and review DTOs, including aspect sentiment
  domain/entities/        Cafe and review entities
  presentation/
    models/               Models used by the UI
    providers/            Authentication, theme, language, and sample data
    screens/              Onboarding, login, home, detail, map, search, and profile
    widgets/              Reusable UI components
pubspec.yaml              Flutter dependencies and assets
```

## Development

Install Flutter with a Dart SDK compatible with `pubspec.yaml`, then run:

```bash
flutter pub get
flutter run
```

For Google sign-in, use the matching Firebase project configuration and register the signing certificate for the Android build. Platform setup must be completed before testing sign-in on a device.

## Koneksi backend tanpa mengganti IP

Dari root repositori PBL, untuk Android yang terhubung lewat ADB (USB atau wireless debugging):

```powershell
.\scripts\run-mobile.ps1
# Jika lebih dari satu perangkat:
.\scripts\run-mobile.ps1 -DeviceId <id-dari-adb-devices>
```

Launcher menyiapkan `adb reverse`, menjalankan backend dari `backend/.venv` jika belum aktif,
memeriksa `/health`, lalu menjalankan Flutter dengan alamat tetap `127.0.0.1:8000`.
Perubahan IP Wi-Fi komputer tidak memengaruhi koneksi ini. USB debugging harus sudah diizinkan.
Backend memerlukan `.env`, database, dan dependensi yang telah disiapkan.
Backend berjalan sebagai proses terpisah; PID dan lokasi log dicetak. Untuk menghentikannya,
gunakan `Stop-Process -Id <PID-yang-dicetak>` setelah selesai.

Untuk ponsel tanpa koneksi ADB, gunakan jaringan LAN yang sama:

```powershell
.\scripts\run-mobile.ps1 -Connection lan
```

IP semua adapter LAN aktif diambil ulang pada setiap run dan diteruskan melalui dart-define.
Jalankan ulang launcher setelah IP/jaringan berubah. Backend harus listen pada `0.0.0.0`
dan firewall/jaringan harus mengizinkan koneksi ponsel; beberapa Wi-Fi kampus memblokir
komunikasi antarperangkat. Mode ADB menghindari ketergantungan pada akses LAN tersebut.
`-Port 8001` mendukung port lain dan `-PrepareOnly` menyiapkan koneksi tanpa menjalankan Flutter.
Jika backend lama masih aktif, hentikan/restart agar `/health` mengembalikan
`{"status":"ok","service":"cafind-api",...}`. Launcher menolak server lain pada port yang sama.

Jika menjalankan `flutter run` langsung, siapkan koneksi terlebih dahulu:

```powershell
adb reverse tcp:8000 tcp:8000
flutter run
```

Alamat remote/deployment dapat ditentukan dengan `--dart-define=API_BASE_URL=https://...`.
Aplikasi memprioritaskan alamat eksplisit yang sehat. Saat koneksi gagal, request yang aman
diulang maksimal sekali; request bersamaan menunggu satu proses discovery yang sama.
Probing memeriksa identitas Cafind pada `/health`, bukan sekadar respons HTTP 200.
Endpoint health memeriksa proses API, bukan kesiapan database; error database tetap perlu
diperiksa di log backend. APK yang berjalan tanpa ADB maupun akses LAN memerlukan URL backend
stabil yang dapat dijangkau (misalnya server deployment).

## Notifikasi rekomendasi kafe

Buka **Profil → Pengaturan → Rekomendasi kafe**, lalu beri izin lokasi dan notifikasi.
Cafind memilih satu kafe secara acak dalam radius 5 km dari lokasi yang dibaca saat
aplikasi dibuka. Jika ada pilihan lain, Cafind menghindari kafe dari notifikasi sebelumnya.
Kafe populer memiliki sedikitnya 100 ulasan. Label **Baru di Cafind** berarti kafe
masuk katalog dalam 30 hari terakhir.

Cafind menjadwalkan satu notifikasi lokal sekitar pukul 12.00 waktu ponsel. Ketuk
notifikasi untuk membuka detail kafe. Buka kembali Cafind setelah notifikasi muncul
agar aplikasi bisa menjadwalkan rekomendasi berikutnya. Mematikan sakelar membatalkan
notifikasi terjadwal. Aplikasi hanya meminta lokasi saat dibuka.

Jalankan `alembic upgrade head` dari direktori `backend` sebelum memperbarui API.
Di dashboard `/admin/cafes`, pilih **Edit** pada kafe. Isi ringkasan promo, tautan pengumuman
resmi kafe, tanggal dan jam kedaluwarsa dalam WIB, serta kunci API admin, lalu klik
**Save Changes**. Centang **Hapus promo dari rekomendasi berikutnya** untuk mencabut promo.

Promo juga dapat diisi lewat `PATCH /api/admin/cafes/{cafe_id}` dengan header `X-API-Key`.
Gunakan format JSON berikut.

```json
{
  "notification_promo": {
    "summary": "Diskon 20% untuk es kopi susu",
    "source_url": "https://example.com/pengumuman-promo",
    "ends_at": "2027-01-15T20:00:00+07:00"
  }
}
```

Ganti URL dan tanggal contoh dengan sumber resmi dan masa berlaku sebenarnya.
API hanya memilih promo yang masih berlaku pada waktu notifikasi dijadwalkan.
Kirim `{"notification_promo": null}` untuk menarik promo dari rekomendasi berikutnya.
Notifikasi lokal yang sudah terjadwal memuat informasi saat rekomendasi dipilih.

## CI/CD Android

[Workflow Mobile Android](../.github/workflows/mobile.yml) menjalankan analisis,
tes Flutter, dan build APK uji pada PR dan push perubahan mobile ke `main`.
Setelah lulus, APK tersedia di **Actions → Artifacts**. Tag `mobile-v*`, misalnya
`mobile-v1.0.0`, juga menerbitkan APK sebagai prarilis di **GitHub Releases**.
Workflow dapat dijalankan manual dari tab **Actions**.

Isi variabel repositori `API_BASE_URL` dengan URL HTTPS backend agar APK bisa
digunakan di luar jaringan pengembangan. Tanpa variabel itu, gunakan koneksi ADB
atau emulator. APK CI menggunakan tanda tangan debug dari runner. Untuk menguji
Google sign-in dan pembaruan aplikasi, gunakan sertifikat penandatanganan tetap
yang sudah didaftarkan di Firebase.
