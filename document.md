DRAFT TEST CASE & TEST SCENARIO PROPOSAL PBL
KELOMPOK 2
PENJAMINAN MUTU PERANGKAT LUNAK
Disusun Oleh:
Nabillah Umi Purnama 244107020054
Nayla Akas Oktavia 244107020038
Rafi Adrian Prasetya 244107020026
Rifqi Aries Saputra 244107020175
Kelas : TI-2H
PROGRAM STUDI D-IV SISTEM INFORMASI BISNIS
JURUSAN TEKNOLOGI INFORMASI
POLITEKNIK NEGERI MALANG
2026

1.  Daftar Test Scenario

1)  TS - 01 : Autentikasi dan Manajemen Sesi
2)  TS - 02 : Fungsionalitas Semantic Search
3)  TS - 03 : Halaman Utama dan UI Interaction
4)  TS - 04 : Halaman Detail dan Peta OpenStreetMap
5)  TS - 05 : Penanganan Error dan Stabilitas

2.  Detail Test Case berdasarkan Test Scenario
    Test ID Skenario Tujuan Syarat kondisi Langkah Uji Ekspektasi Hasil
    Uji
    TC - 01 TS - 01 Login Aplikasi baru 1. Buka aplikasi Pengguna
    | menggunakan | diinstal, | 2. Klik "Masuk | berhasil masuk |
    | ------------- | ---------------- | ---------------- | ----------------- |
    | akun Google | pengguna ada di | dengan | dan dialihkan ke |
    | | halaman Get | Google" | Home Screen |
    | | Started | 3. Pilih akun | |
    Google
    TC - 02 TS - 01 Login sebagai Aplikasi baru 1. Klik "Jelajahi Pengguna
    | Guest | diinstal, | Tanpa Akun" | dialihkan ke |
    | ------ | ---------------- | ------------ | ------------- |
    | | pengguna ada di | | Home Screen |
    | | halaman Get | | dengan akses |
    | | Started | | mode tamu |
    TC - 03 TS - 01 Verifikasi Pengguna sudah 1. Tutup aplikasi Aplikasi
    | Session | login sebelumnya | secara paksa | langsung masuk |
    | -------- | ----------------- | ------------- | --------------- |
    | | | (kill app) | ke Home Screen |
    tanpa meminta
    login ulang
    TC - 04 TS - 01 Logout dari Pengguna dalam 1. Buka tab Sesi terhapus
    | aplikasi | keadaan login | Profile. | dan pengguna |
    | --------- | -------------- | ---------------- | ---------------- |
    | | | 2. Klik tombol | dikembalikan ke |
    | | | "Log Out". | halaman Login |
    TC - 05 TS - 01 Upgrading Pengguna masuk 1. Buka tab Akun guest
    | akun Guest ke | dalam mode | Profile | berhasil |
    | -------------- | ----------- | -------- | --------- |
    akun Google Guest dan berada 2. Klik tombol dikonversi ke
    | | di tab Profile | “Daftar” pada | akun Google |
    | --- | ---------------- | -------------- | ------------ |
    | | | pendaftaran | dan status |
    | | | akun | anonim |
    | | | 3. Pilih akun | diperbarui |
    Google

TC - 06 TS-02 Pencarian Pengguna berada 1. Ketik "cafe Menampilkan
| | dengan Natural | di Home Screen | sepi buat | animasi loading. |
| --- | --------------- | --------------- | ------------------ | ----------------- |
| | Language | | nugas" di | Setelah selesai, |
| | | | search bar. | muncul daftar |
| | | | 2. Tekan Enter / | cafe yang |
| | | | tombol Cari. | relevan dengan |
tags (misal:
Quiet, WFC)
TC - 07 TS-02 Verifikasi Koneksi internet 1. Masukkan Daftar
| | Response Time | stabil | query | rekomendasi |
| --- | --------------- | ------- | ----------------- | ------------- |
| | API di bawah 3 | | pencarian | muncul dalam |
| | detik | | 2. Hitung waktu | waktu kurang |
| | | | sejak tombol | dari 3 detik |
cari ditekan
hingga daftar
muncul
TC - 08 TS-02 Pencarian Pengguna berada 1. Kosongkan Menampilkan
| | dengan query | di Home Screen | search bar. | pesan validasi |
| --- | ------------- | --------------- | ----------------- | --------------- |
| | kosong | | 2. Tekan tombol | "Masukkan |
| | | | Cari | kriteria |
pencarian" dan
tidak memanggil
API Cloud
TC - 09 TS-02 Pencarian Pengguna berada 1. Ketik "☕ 👾 Aplikasi tidak
| | menggunakan | di Home Screen | @#$" di | crash (server |
| --- | ------------ | --------------- | ----------------- | ------------------ |
| | emoji | | search bar. | tidak error 500), |
| | | | 2. Tekan tombol | menampilkan |
| | | | Cari | pesan "Tidak |
ada rekomendasi
yang sesuai"
dengan rapi
TC - 10 TS - 02 Filter Pengguna berada 1. Buka tab Sistem
| | berdasarkan | di tab Search | Search | menampilkan |
| --- | --------------- | --------------- | -------------------- | ----------------- |
| | aspek cafe | | 2. Klik tab ABSA | daftar cafe yang |
| | (ABSA Filter) | | Filter | sesuai dengan |
| | | | 3. Pilih chip aspek | kombinasi aspek |
| | | | (misal: wifi | yang dipilih |
cepat, cocok
kerja) 4. Klik tombol
"Terapkan
Filter"

TC - 11 TS - 03 Menyimpan Pengguna berada 1. Pilih salah satu Cafe berhasil
cafe ke daftar di Home Screen cafe pada ditambahkan ke
| | Favorit | | kartu | daftar "Cafe |
| --- | -------- | --- | ------------- | ------------- |
| | | | Rekomendasi | tersimpan" |
TC - 12 TS - 03 Membuka Pengguna berada 1. Buka tab Menampilkan
daftar Favorit / di tab Profile Profile daftar cafe yang
| | Riwayat | | 2. Klik menu | telah disimpan |
| --- | -------- | --- | -------------- | --------------- |
| | | | "Cafe | atau riwayat |
| | | | tersimpan" | pencarian |
| | | | atau "Riwayat | pengguna |
pencarian"
TC - 13 TS - 03 Menampilkan Pengguna berada 1. Buka Home Kartu cafe
| | indikator aspek | di Home Screen | Screen | menampilkan |
| --- | ---------------- | --------------- | -------------- | ----------------- |
| | rating dan busy | | 2. Perhatikan | grafik indikator |
| | time cafe | | kartu cafe | (Price, Taste, |
| | | | pada bagian | Service) serta |
| | | | "Rekomendasi | info jam sibuk |
| | | | Untukmu" | (Busy time) |
secara lengkap
TC - 14 TS - 03 Membuka Pengguna berada 1. Buka tab Aplikasi
| | menu Ulasan | di tab Profile | Profile | membuka daftar |
| --- | ------------ | ---------------- | ---------------- | --------------- |
| | Saya | | 2. Klik menu | ulasan/rating |
| | | | "Ulasan saya" | cafe yang |
pernah ditulis
oleh pengguna
TC - 15 TS - 03 Membuka Pengguna berada 1. Buka tab Aplikasi
| | menu | di tab Profile | Profile | menampilkan |
| --- | ------------ | ---------------- | --------------- | ------------ |
| | Pengaturan | | 2. Klik menu | halaman |
| | | | "Pengaturan" | pengaturan |
aplikas
TC - 16 TS - 04 Halaman Detail Pengguna berada 1. Klik salah satu Aplikasi
| | Cafe | di Home Screen | item cafe pada | membuka |
| --- | ----- | --------------- | --------------- | ---------------- |
| | | | bagian | halaman detail |
| | | | "Rekomendasi | yang memuat |
| | | | Untukmu" | alamat, rating, |
dan indikator
(Price, Taste,
Service, WFC)
TC - 17 TS - 04 Verifikasi titik Pengguna berada 1. Klik tab Map Peta
| | Peta | di tab Map | pada Bottom | OpenStreetMap |
| --- | -------------- | ------------ | ------------ | -------------- |
| | OpenStreetMap | | Navigation | Malang |

berhasil dimuat
lengkap dengan
overlay "Cafe
Map" dan
pinpoint lokasi
TC - 18 TS - 05 Error handling Perangkat tidak 1. Buka aplikasi 1. Aplikasi
| saat tidak ada | terhubung ke | atau lakukan | menampilkan |
| --------------- | -------------------- | ---------------- | ------------ |
| koneksi | internet (offline / | pencarian cafe | pesan error |
| internet | airplane mode) | | "Tidak ada |
koneksi internet"
tanpa
mengalami
crash
TC - 19 TS - 05 Simulasi API Server 1. Lakukan Aplikasi
| Timeout | mengalami | pencarian di | menampilkan |
| -------- | ----------- | --------------- | ------------------ |
| | kelambatan | tab Search | indikator |
| | response | 2. Tahan/ | loading lalu |
| | | simulasikan | pesan "Koneksi |
| | | response | ke server |
| | | server | terputus/timeout, |
| | | melebihi batas | silakan coba |
| | | waktu | lagi" |
