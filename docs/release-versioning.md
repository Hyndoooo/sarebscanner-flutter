# Versioning Release Android dan Windows

## Konfigurasi project saat ini

Sumber versi bersama untuk target Flutter adalah field `version` di
`pubspec.yaml`. Nilainya saat panduan ini dibuat adalah:

```yaml
version: 1.0.0+1
```

Project sudah meneruskan nilai ini ke kedua platform:

- Android: `android/app/build.gradle.kts` menetapkan `versionCode =
  flutter.versionCode` dan `versionName = flutter.versionName`.
- Windows: `windows/runner/CMakeLists.txt` meneruskan macro versi Flutter ke
  `windows/runner/Runner.rc`, yang mengisi metadata `FILEVERSION`,
  `PRODUCTVERSION`, `FileVersion`, dan `ProductVersion`.

Karena pemetaan sudah tersedia, biasanya cukup ubah `version` di `pubspec.yaml`;
jangan menambahkan nomor versi kedua yang berbeda di Gradle atau `Runner.rc`.

## Hubungan nama versi dan nomor build

Formatnya:

```text
version: <version-name>+<build-number>
```

Contoh project saat ini, `1.0.0+1`:

| Nilai | Makna | Android | Windows |
| --- | --- | --- | --- |
| `1.0.0` | Nama versi yang terlihat, biasanya mengikuti `major.minor.patch`. | `versionName = "1.0.0"` | Versi string pada metadata file/product. |
| `1` | Nomor build internal yang dinaikkan untuk setiap release. | `versionCode = 1`, integer yang dipakai Android untuk membandingkan update. | Komponen build pada metadata versi numerik, dengan komponen versi dari nama versi. |
| `com.example.sarebscanner` | Identitas paket Android, bukan bagian dari nomor versi. | `applicationId`; harus tetap sama agar Android mengenali instalasi sebagai aplikasi yang sama. | Tidak berlaku sebagai `applicationId` Windows. |

`namespace` pada Gradle saat ini juga bernilai `com.example.sarebscanner`, tetapi
`namespace` dan `applicationId` memiliki fungsi berbeda. Untuk menjaga identitas
instalasi Android, yang paling penting adalah tidak mengganti
`applicationId`.

## Cara menaikkan versi untuk release

Untuk release berikutnya, misalnya patch release setelah `1.0.0+1`, ubah hanya
field `version` di `pubspec.yaml`:

```yaml
version: 1.0.1+2
```

Artinya versi yang ditampilkan menjadi `1.0.1` dan nomor build menjadi `2`.
Naikkan nomor build pada setiap release baru, termasuk jika nama versi tidak
berubah. Untuk perubahan fitur besar, naikkan bagian major/minor/patch sesuai
kebijakan versi project, tetapi pastikan build number tetap meningkat.

Setelah menyimpan perubahan, build dari root project:

```powershell
flutter build appbundle --release
flutter build apk --release
flutter build windows --release
```

`appbundle` biasanya dipakai untuk Google Play; APK berguna untuk pengujian
langsung. Windows menghasilkan bundle aplikasi release di
`build\windows\x64\runner\Release` (lokasi dapat berbeda sesuai generator
build).

Jika memakai opsi `--build-name` atau `--build-number` pada perintah build,
gunakan nilai yang sama untuk seluruh target yang ingin dirilis bersama.
Opsi tersebut hanya mengubah build itu dan tidak memperbarui `pubspec.yaml`;
lebih aman menjadikan field `version` sebagai sumber kebenaran project.

## Jaga identitas agar aplikasi dapat diperbarui

### Android

- Pertahankan `applicationId = "com.example.sarebscanner"` pada
  `android/app/build.gradle.kts`. Mengubahnya membuat Android menganggap APK
  sebagai aplikasi berbeda, bukan pembaruan.
- Pertahankan signing key/keystore yang sama dengan release sebelumnya.
  Mengganti key dapat menyebabkan APK ditolak sebagai update. Ikuti
  [panduan keystore](android-release-keystore.md) dan simpan backup key dengan
  aman.
- Naikkan `versionCode` (melalui angka setelah `+`) setiap kali merilis update.
  Android/Google Play menolak versi dengan `versionCode` yang tidak lebih tinggi
  dari versi yang sudah dipasang/diunggah. `versionName` dapat berubah untuk
  menyampaikan versi yang lebih mudah dibaca.

Saat ini `applicationId` masih `com.example.sarebscanner`. Panduan ini tidak
mengubahnya. Jika aplikasi sudah diterbitkan dengan ID tersebut, jangan
menggantinya untuk release berikutnya.

### Windows

Windows tidak memakai `versionCode` atau `applicationId` Android. Nomor versi
di `Runner.rc` adalah metadata executable; ia sendiri tidak menentukan
identitas atau mekanisme update Windows.

Project saat ini membangun executable bernama `sarebscanner.exe` dari
`windows/CMakeLists.txt` dan belum memiliki konfigurasi MSIX. Pertahankan nama
executable untuk distribusi yang mengandalkan nama/lokasi file. Jika kelak
mendistribusikan melalui MSIX/Store atau installer, pertahankan package
identity, publisher, dan product/upgrade identity yang dipakai installer
sebelumnya; naikkan versi paket sesuai aturan saluran distribusi tersebut.

## Catatan signing

Versioning tidak mengatur signing. Pada konfigurasi Android saat ini,
`buildTypes.release` masih menggunakan signing debug. Sebelum mendistribusikan
release Android sungguhan, konfigurasikan release signing dengan keystore
permanen yang sama untuk update berikutnya. Jangan mengganti application ID
atau signing key sebagai cara menaikkan versi.
