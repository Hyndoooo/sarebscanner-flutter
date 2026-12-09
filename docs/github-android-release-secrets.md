# GitHub Repository Secrets untuk Android Release Signing

Panduan ini memakai lokasi dan nama file project:

- Keystore: `android/app/upload-keystore.jks`
- Properties: `android/key.properties`
- Path `storeFile` di properties: `app/upload-keystore.jks` (relatif ke
  direktori `android`)

`android/app/build.gradle.kts` project ini sudah membaca `key.properties` dan
memakai signing config release. Workflow membuat file tersebut sementara dari
Repository Secrets sebelum build; build debug lokal tetap dapat berjalan tanpa
keystore.

## 1. Encode keystore ke Base64

Dari PowerShell pada root repository, encode JKS langsung ke clipboard supaya
isinya tidak tercetak di terminal:

```powershell
$bytes = [System.IO.File]::ReadAllBytes("android\app\upload-keystore.jks")
$encodedKeystore = [Convert]::ToBase64String($bytes)
Set-Clipboard -Value $encodedKeystore
Remove-Variable bytes, encodedKeystore
```

Paste isi clipboard ke GitHub Secret pada langkah berikutnya. Base64 hanya
encoding, bukan enkripsi; perlakukan hasilnya seperti file keystore dan jangan
memasukkannya ke log, commit, issue, atau chat. Setelah Secret tersimpan, Anda
bisa mengosongkan clipboard dengan `Set-Clipboard -Value ""`.

## 2. Buat Repository Secrets

Di repository GitHub, buka **Settings → Secrets and variables → Actions**,
lalu pilih **New repository secret**. Buat secret berikut:

| Nama secret | Isi |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Hasil Base64 dari file JKS. |
| `ANDROID_KEYSTORE_PASSWORD` | Password keystore yang dimasukkan saat menjalankan `keytool`. |
| `ANDROID_KEY_PASSWORD` | Password key untuk alias tersebut. Jika saat pembuatan key Anda memakai password keystore yang sama, gunakan password yang sama. |
| `ANDROID_KEY_ALIAS` | Alias key, misalnya alias yang Anda pilih ketika membuat keystore. |

Masukkan nilainya langsung ke formulir GitHub, bukan ke file workflow. Alias
bukan password, tetapi menyimpannya sebagai Secret membuat workflow konsisten
dan menghindari nilai konfigurasi di source. Nilai secret harus satu baris;
workflow meng-escape karakter khusus agar valid sebagai Java properties.

## 3. Ambil secrets dari GitHub Actions

Tambahkan step berikut setelah checkout/setup Flutter dan Java, tetapi sebelum
perintah build release. Contoh ini untuk runner Linux (`ubuntu-latest`):

```yaml
- name: Restore Android signing files
  shell: bash
  env:
    ANDROID_KEYSTORE_BASE64: ${{ secrets.ANDROID_KEYSTORE_BASE64 }}
    ANDROID_KEYSTORE_PASSWORD: ${{ secrets.ANDROID_KEYSTORE_PASSWORD }}
    ANDROID_KEY_PASSWORD: ${{ secrets.ANDROID_KEY_PASSWORD }}
    ANDROID_KEY_ALIAS: ${{ secrets.ANDROID_KEY_ALIAS }}
  run: |
    set -euo pipefail
    : "${ANDROID_KEYSTORE_BASE64:?Missing ANDROID_KEYSTORE_BASE64 secret}"
    : "${ANDROID_KEYSTORE_PASSWORD:?Missing ANDROID_KEYSTORE_PASSWORD secret}"
    : "${ANDROID_KEY_PASSWORD:?Missing ANDROID_KEY_PASSWORD secret}"
    : "${ANDROID_KEY_ALIAS:?Missing ANDROID_KEY_ALIAS secret}"

    printf '%s' "$ANDROID_KEYSTORE_BASE64" | base64 --decode > android/app/upload-keystore.jks
    python3 - <<'PY'
    import os
    from pathlib import Path

    def escape_property(value):
        escaped = []
        for index, char in enumerate(value):
            codepoint = ord(char)
            if char == "\\":
                escaped.append("\\\\")
            elif char == "\t":
                escaped.append("\\t")
            elif char == "\n":
                escaped.append("\\n")
            elif char == "\r":
                escaped.append("\\r")
            elif char == "\f":
                escaped.append("\\f")
            elif char in "=:#!":
                escaped.append("\\" + char)
            elif char == " " and index == 0:
                escaped.append("\\ ")
            elif codepoint > 0x7E:
                if codepoint <= 0xFFFF:
                    escaped.append(f"\\u{codepoint:04x}")
                else:
                    codepoint -= 0x10000
                    high = 0xD800 + (codepoint >> 10)
                    low = 0xDC00 + (codepoint & 0x3FF)
                    escaped.append(f"\\u{high:04x}\\u{low:04x}")
            else:
                escaped.append(char)
        return "".join(escaped)

    values = {
        "storePassword": os.environ["ANDROID_KEYSTORE_PASSWORD"],
        "keyPassword": os.environ["ANDROID_KEY_PASSWORD"],
        "keyAlias": os.environ["ANDROID_KEY_ALIAS"],
        "storeFile": "app/upload-keystore.jks",
    }
    if any("\n" in value or "\r" in value for value in values.values()):
        raise SystemExit("Signing properties must be single-line values.")

    contents = "".join(
        f"{key}={escape_property(value)}\n" for key, value in values.items()
    )
    Path("android/key.properties").write_text(contents, encoding="ascii")
    PY
    chmod 600 android/app/upload-keystore.jks android/key.properties

- name: Build signed Android APK
  run: flutter build apk --release

- name: Remove signing files
  if: always()
  shell: bash
  run: rm -f android/key.properties android/app/upload-keystore.jks
```

GitHub Actions mengisi variabel environment dari ekspresi
`${{ secrets.NAMA_SECRET }}` saat workflow berjalan. Script menggunakan
variabel tersebut untuk membuat file yang dibaca konfigurasi Gradle; nilai
secret tidak ditulis sebagai literal di YAML dan tidak dicetak ke log. Jangan
menambahkan `echo`/`cat` untuk menampilkan nilai secret atau file properties,
jangan mengaktifkan shell tracing (`set -x`), dan jangan mengunggah keystore
atau `key.properties` sebagai artifact.

Jalankan workflow signing hanya dari event dan branch tepercaya, misalnya
`workflow_dispatch` atau tag release. Workflow dari pull request fork tidak
menerima repository secrets. Jangan mencoba mengatasi batasan itu dengan
menyalin secrets ke workflow PR. Untuk approval tambahan, gunakan GitHub
Environment dengan required reviewers.

Pertahankan keystore dan password yang sama untuk release berikutnya agar
Android menerima aplikasi sebagai pembaruan. Mengganti secret dengan keystore
lain berarti mengganti signing identity. File `key.properties` dan keystore
tetap diabaikan oleh `android/.gitignore`; workflow hanya membuat keduanya
sementara pada runner.
