# Batik Celaket – Aplikasi Mobile Pelanggan (Flutter)

13 layar sesuai desain: Welcome, Login, Register, Beranda, Produk (+filter), Detail Produk, Keranjang, Checkout,
Pesanan Saya, Tentang Kami, Profil Saya, Pengaturan Akun, dan Kamera (coba busana).

## Menjalankan

Butuh Flutter 3.22+ (Dart 3.3+). Folder ini hanya berisi kode aplikasi; buat folder platform Android, iOS, dan Web:

```bash
cd mobile
flutter create --org com.batikcelaket --project-name batik_celaket --platforms android,ios,web .
flutter pub get
flutter run
```

Untuk sementara menjalankan aplikasi di Chrome:

```bash
flutter run -d chrome --web-port 5001
```

Backend mengizinkan origin Chrome tersebut melalui `CORS_ORIGIN` di `backend/.env`.

Jika `flutter create` membuat `test/widget_test.dart`, hapus file tes contoh tersebut karena masih mengacu ke aplikasi `MyApp` bawaan Flutter.

### Ikon aplikasi Android

`web/logo-celaket.png` dipakai untuk aset web; ikon launcher APK terpisah di `android/app/src/main/res/mipmap-*/ic_launcher.png`. Setelah mengganti logo, perbarui ikon mipmap, build APK baru, lalu pasang APK tersebut di perangkat Android.

### Menghubungkan HP Android melalui USB debugging

Database MySQL tidak diakses langsung oleh aplikasi mobile. HP mengakses REST API backend yang berjalan di komputer; backend-lah yang terhubung ke MySQL di `localhost`.

1. Nyalakan **USB debugging**, sambungkan HP, lalu pastikan perangkat terdeteksi dengan `adb devices` dan statusnya `device`.
2. Jalankan MySQL dan backend di komputer (`cd ../backend`, lalu `npm run dev`). Pastikan `http://localhost:5000/api/health` menampilkan status berhasil.
3. Di terminal lain buat port reverse USB:
   ```bash
   adb reverse tcp:5000 tcp:5000
   ```
4. Dari folder `mobile`, jalankan aplikasi dengan API diarahkan ke localhost HP yang diteruskan ke komputer:
   ```bash
   flutter run --dart-define=API_URL=http://127.0.0.1:5000
   ```

`10.0.2.2` hanya untuk emulator Android, bukan HP fisik. Jika koneksi USB terputus atau aplikasi dijalankan ulang dari perintah lain, cek/ulang `adb reverse tcp:5000 tcp:5000`. Untuk pembayaran Midtrans, backend tetap harus aktif dan tunnel HTTPS ngrok tetap berjalan agar notifikasi dapat diterima.

### Pengaturan platform (wajib sekali)

**Android** – `android/app/src/main/AndroidManifest.xml`
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<application ... android:usesCleartextTraffic="true">   <!-- agar boleh http:// saat development -->
```

**iOS** – `ios/Runner/Info.plist`
```xml
<key>NSCameraUsageDescription</key><string>Dipakai untuk mengambil foto coba busana.</string>
<key>NSAppTransportSecurity</key><dict><key>NSAllowsLocalNetworking</key><true/></dict>
```

### Menghubungkan ke backend

Jalankan backend (`../backend`, `npm run dev`). Alamat API otomatis:
- Emulator Android → `http://10.0.2.2:5000`
- Chrome / iOS Simulator / desktop → `http://localhost:5000`
- HP fisik (satu Wi-Fi dengan komputer):
  `flutter run --dart-define=API_URL=http://192.168.1.10:5000`

Build rilis memakai backend Railway secara default. Buat APK dengan:
```bash
flutter build apk --release --dart-define=API_URL=https://batik-celaket-malang-backend-production.up.railway.app
```
Jika `API_URL` diberikan, nilainya mengesampingkan alamat default.

Jalankan ulang `npm run db:init` di backend agar role `PELANGGAN` ditambahkan ke tabel `users`.

### Memilih alamat dari peta

Form alamat menyediakan **Pilih titik di peta** untuk menggeser pin atau memakai lokasi perangkat. Setelah menekan **Gunakan titik ini**, aplikasi meminta OpenStreetMap Nominatim mengisi jalan, kota/kabupaten, provinsi, dan kode pos yang tersedia; hasilnya tetap bisa diedit. Kode pos mungkin tidak tersedia untuk semua titik. Izin GPS hanya diminta jika tombol lokasi saat ini digunakan.

Setelah server mengonfirmasi penyimpanan alamat, hasil langsung diperbarui di daftar lokal aplikasi sehingga pengguna tidak perlu keluar lalu membuka halaman kembali.

Peta menggunakan tile OpenStreetMap dan reverse geocoding Nominatim tanpa Google API key. Koordinat yang dipilih dikirim ke Nominatim untuk pencarian alamat. Atribusi OpenStreetMap ditampilkan pada peta; penggunaan layanan publik harus mengikuti kebijakan penggunaan tile dan Nominatim, sehingga untuk trafik tinggi/produksi skala besar gunakan penyedia atau instance geocoding yang sesuai.

## Gambar

Foto produk/banner belum ada di proyek ini, jadi aplikasi memakai gambar cadangan bermotif batik.
Letakkan foto Anda di `assets/images/` dengan nama file seperti di `assets/images/README.txt`.

## Yang sudah terhubung ke backend vs masih contoh

| Fitur | Status |
|---|---|
| Register, Login, Logout, pulihkan sesi saat app dibuka | ✅ API Express (role `PELANGGAN`) |
| Nama & email di Profil / Pengaturan / Checkout | ✅ dari akun yang login |
| Ubah nama, email, dan nomor telepon | ✅ tersimpan melalui API profil pelanggan |
| Beranda, produk, kategori, detail produk | ✅ API Express (`GET /api/products`, `/api/products/:id`, `/api/categories`) |
| Keranjang | ✅ lokal di perangkat; isi pesanan diverifikasi ulang terhadap stok/harga backend saat checkout |
| Pesanan dan snapshot alamat pengiriman | ✅ API Express; status berubah ke Diproses setelah Midtrans mengonfirmasi pembayaran |
| Alamat tersimpan | ✅ CRUD alamat pelanggan, termasuk alamat utama untuk checkout |
| Pengiriman dan konfirmasi diterima | ✅ Pelanggan melihat kurir/resi; admin menandai Dikirim; pelanggan mengonfirmasi Pesanan Diterima untuk mengubah status ke Selesai |
| Pembatalan | ✅ Pelanggan dapat membatalkan pesanan sebelum pembayaran; Midtrans membatalkan transaksi lebih dulu |
| Favorit produk | ✅ Disimpan per akun pelanggan |
| Ulasan produk | ✅ Hanya untuk item pesanan selesai dan dapat diulas satu kali |
| Voucher checkout | ✅ Validasi dan hitung diskon di backend; maksimal satu voucher per pesanan |
| Aktivitas profil (Pesanan, Belum Bayar, Dikirim, Selesai) | ✅ setiap ringkasan membuka daftar pesanan dengan filter terkait |
| Tentang Kami | ✅ galeri dokumentasi dari Cloudinary; placeholder ditampilkan jika foto belum diunggah |
| Logo toko | ✅ menggunakan foto logo yang sama dengan dashboard admin; logo bawaan dipakai jika logo belum diatur |
| Hubungi toko | ✅ WhatsApp toko terbuka melalui tautan wa.me |
| Checkout dan pembayaran | ✅ Midtrans Snap Sandbox; gunakan `MIDTRANS_SERVER_KEY` di backend, jangan di aplikasi |
| Login Google/nomor telepon dan OTP kata sandi | ⏳ menunggu konfigurasi Firebase Authentication |
| Hapus akun | Tidak ditampilkan di aplikasi |
| Chatbot batik | ✅ tanya jawab melalui Gemini; jawaban produk memakai katalog aktif dari database |

Data contoh keranjang dan pesanan dimatikan secara default di `lib/core/config.dart` agar checkout memakai stok, harga, dan pesanan backend.

Logo toko dimuat dari `GET /api/store/logo` saat aplikasi dijalankan dan saat kembali ke foreground. Ubah logo melalui menu **Logo Toko** di dashboard admin; perubahan akan digunakan aplikasi mobile pada pemuatan berikutnya.

## Arsitektur dan struktur

```
lib/
├── main.dart
├── core/                     konfigurasi, theme, dan ApiClient
├── features/
│   ├── auth/{models,views,viewmodels,repositories}/
│   ├── catalog/{models,views,viewmodels,repositories}/
│   ├── cart/{models,views,viewmodels,repositories}/
│   ├── orders/{models,views,viewmodels,repositories}/
│   ├── shell/{views,viewmodels,repositories}/
│   ├── chatbot/               tampilan dan repository chatbot Gemini
│   ├── more/views/            tentang kami
│   ├── demo/repositories/     data contoh lokal
│   └── shared/models/         barrel export model
└── widgets/                   komponen UI bersama
```

Setiap fitur mengikuti pola **View → ViewModel → Repository → API/data source**, dengan model domain pada folder `models/`. ViewModel menggunakan `ChangeNotifier` dan Provider; view hanya mengelola presentasi serta interaksi UI.
