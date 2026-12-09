# Panduan Android Release Keystore

Panduan ini mengikuti konfigurasi Android project saat ini:

- Gradle Wrapper: `8.12` (`android/gradle/wrapper/gradle-wrapper.properties`)
- Android Gradle Plugin: `8.9.1`
- Kotlin Gradle Plugin: `2.3.0`
- App module menggunakan Kotlin DSL: `android/app/build.gradle.kts`

AGP 8.9.1 memerlukan JDK 17. Periksa Java dan ketersediaan `keytool` dari
PowerShell:

```powershell
java -version
keytool -help
```

Pastikan `keytool` berasal dari instalasi JDK yang sesuai dan tersedia di `PATH`.

## 1. Buat keystore

Dari direktori root project, jalankan:

```powershell
keytool -genkeypair -v -keystore android\app\upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

`keytool` akan meminta password keystore dan informasi pemilik sertifikat
(nama, unit, organisasi, kota, negara bagian/provinsi, serta kode negara).
Gunakan informasi organisasi/pemilik yang sesuai. Saat diminta password untuk
key, tekan Enter jika ingin memakai password keystore yang sama.

Arti parameternya:

| Parameter | Fungsi |
| --- | --- |
| `-genkeypair` | Membuat pasangan private key dan public key beserta sertifikatnya. |
| `-v` | Menampilkan informasi proses dengan lebih terperinci. |
| `-keystore android\app\upload-keystore.jks` | Menentukan file keystore yang dibuat. Lokasinya berada di app module. |
| `-keyalg RSA` | Memilih algoritma RSA untuk key. |
| `-keysize 2048` | Menentukan ukuran key RSA sebesar 2048 bit. |
| `-validity 10000` | Masa berlaku sertifikat dalam hari. |
| `-alias upload` | Nama untuk key di dalam keystore; harus sama dengan `keyAlias` di konfigurasi. |

Simpan password dan file keystore dengan aman, serta buat backup terenkripsi.
Kehilangan key dapat menghalangi pembaruan aplikasi yang sudah dipublikasikan.
Jangan kirim file keystore atau password ke repository maupun chat.

File `android/.gitignore` project ini sudah mengabaikan `key.properties`,
`*.keystore`, dan `*.jks`; jangan hapus aturan tersebut.

## 2. Buat `key.properties`

Buat file `android/key.properties` (sejajar dengan `settings.gradle.kts`) dan
isi dengan nilai yang dipakai saat membuat keystore:

```properties
storePassword=PASSWORD_KEYSTORE
keyPassword=PASSWORD_KEY
keyAlias=upload
storeFile=app/upload-keystore.jks
```

Ganti nilai password placeholder, tanpa tanda kutip. Jika saat pembuatan key
Anda menekan Enter untuk menggunakan password keystore yang sama, isi
`keyPassword` dengan password yang sama. `storeFile` adalah path relatif ke
direktori `android` dan dibaca oleh konfigurasi di bawah. Jangan memasukkan
password ke source code atau menambahkan `key.properties` ke Git.

## 3. Konfigurasikan signing pada `build.gradle.kts`

Buka `android/app/build.gradle.kts`.

Tambahkan import berikut di bagian paling atas file, sebelum `plugins`:

```kotlin
import java.util.Properties
```

Setelah blok `plugins { ... }`, muat properties jika file ada:

```kotlin
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}
```

Di dalam blok `android { ... }`, tambahkan `signingConfigs` sebelum
`buildTypes`. Signing config hanya diisi jika properties tersedia; ini
membiarkan build debug tetap berjalan di komputer yang belum memiliki keystore.

```kotlin
signingConfigs {
    create("release") {
        if (keystorePropertiesFile.exists()) {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storePassword = keystoreProperties.getProperty("storePassword")
            storeFile = keystoreProperties.getProperty("storeFile")
                ?.let { rootProject.file(it) }
        }
    }
}
```

Ganti konfigurasi `buildTypes` release yang sekarang memakai signing debug:

```kotlin
buildTypes {
    release {
        signingConfig = signingConfigs.getByName("release")
    }
}
```

Jangan biarkan release memakai `signingConfigs.getByName("debug")`: itu hanya
untuk pengembangan dan bukan identitas signing untuk distribusi. Potongan di
atas tidak mengubah namespace, application ID, versi, atau pengaturan Flutter
lainnya. Tanpa `android/key.properties` release tidak memiliki signing key dan
build release akan gagal pada validasi signing; buat file tersebut sebelum
menjalankan build release.

## 4. Build dan uji APK release

Dari root project, build APK:

```powershell
flutter build apk --release
```

APK hasil build berada di:

```text
build\app\outputs\flutter-apk\app-release.apk
```

Untuk memeriksa sertifikat APK, jalankan `apksigner` dari Android SDK Build
Tools (pastikan Build Tools tersedia di Android SDK dan foldernya ada di `PATH`):

```powershell
apksigner verify --verbose --print-certs build\app\outputs\flutter-apk\app-release.apk
```

Untuk menguji instalasi pada perangkat/emulator yang terhubung dengan ADB:

```powershell
adb devices
adb install -r build\app\outputs\flutter-apk\app-release.apk
```

Buka aplikasi dan uji alur penting pada perangkat tersebut. Jika instalasi
menolak pembaruan karena signature berbeda, uninstall versi lama terlebih
dahulu (ini menghapus data aplikasi), atau gunakan keystore yang sama dengan
versi yang sudah terpasang.

Untuk memeriksa alias dan sertifikat langsung dari keystore:

```powershell
keytool -list -v -keystore android\app\upload-keystore.jks -alias upload
```

Untuk memakai keystore tanpa menyimpannya di GitHub, lanjutkan dengan
[Panduan GitHub Repository Secrets](github-android-release-secrets.md).
