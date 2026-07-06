# KML Import/Export v1.2 — AutoCAD ↔ Google Earth

> **Tool AutoCAD untuk import/export file KML/KMZ ke DWG secara bolak-balik.**  
> Dibangun khusus untuk project **FTTH MyRepublic** dan sejenisnya.

---

## File yang Dibutuhkan

| File | Status | Keterangan |
|------|--------|------------|
| `KML_ImportExport v1.2.fas` | **PUBLIK** | File terkompilasi, siap `APPLOAD` |
| `KML_StyleConfig.csv` | **PUBLIK** | Konfigurasi style layer → folder KML |
| `IDXLAYERS.lsp` | **PUBLIK** | Helper mendata semua nama layer di DWG |

---

## Instalasi

### 1. Load FAS ke AutoCAD

```
APPLOAD → pilih "KML_ImportExport v1.2.fas" → Load
```

Atau drag & drop file `.fas` ke jendela AutoCAD.

### 2. Letakkan CSV di Lokasi yang Tepat

File `KML_StyleConfig.csv` HARUS berada di salah satu dari **3 lokasi** berikut (dicek berurutan):

| Prioritas | Lokasi | Contoh |
|-----------|--------|--------|
| **1** | AutoCAD Support Path *(termasuk folder `acad.exe`)* | `C:\Program Files\Autodesk\AutoCAD 20xx\` |
| **2** | Folder yang sama dengan DWG yang sedang dibuka | `D:\Project\FTTH\` |
| **3** | My Documents | `C:\Users\[user]\Documents\` |

> **Best Practice:** Taruh `KML_ImportExport v1.2.fas` + `KML_StyleConfig.csv` di folder yang sama (rekomendasi: folder `acad.exe` atau `Documents`) biar gampang.

---

## Persiapan Drawing (WAJIB SEBELUM IMPORT/EXPORT!)

### Unit = Meters

```
Ketik: UNITS ↵
Pastikan satuan: Meters (bukan Millimeters / Inches!)
```

> **Ini penyebab #1 kenapa peta gak sinkron atau skala beda.** Kalau setelah import/export ternyata posisi beds, cek dulu `UNITS` kamu.

### GIS Coordinate System

```
Ketik: GEOGRAPHICLOCATION ↵
Set koordinat system yang sesuai dengan area project kamu.
```

**Sudah di-test di:**
- **UTM 51S** — Area Gorontalo & Sulawesi
- **UTM 48U** — Area Jakarta, Tangerang, sekitarnya

Kalau GIS Coordinate System gak diset, tool akan otomatis **menggambar marker visual** (palang merah + teks koordinat) di titik 0,0 — kamu tinggal arahkan `GEOGRAPHICLOCATION` ke situ.

---

## Command: `IMP_KML` — Import KML/KMZ ke DWG

```
Ketik: IMP_KML ↵
```

### Alur:

1. **Pilih file** `.kml` atau `.kmz` yang mau di-import
2. Kalau file `.kmz`, tool akan auto-extract ke folder temp
3. **Cek Geolocation:**
   - Ada → langsung proses
   - Tidak ada → tool gambar **marker palang merah + teks** koordinat di 0,0
4. **Prompt CSF** *(Coordinate Scale Factor)*:
   ```
   Input CSF (Scale Factor) [Enter untuk default: 1.0]:
   ```
   - Default: `1.0`
   - Kalau project scale gede & butuh koreksi akurasi, masukin nilai CSF
   - CSF > 1.0 = memperbesar, CSF < 1.0 = memperkecil
5. **Prompt Block Reference** *(opsional)*:
   ```
   Import Placemark Point sebagai Block Reference? [Y/N] <N>:
   ```
   - `Y` → muncul dialog pilih block → Placemark Point jadi **INSERT block** (berguna buat simbol tiang/ODP custom)
   - `N` / Enter → Placemark Point jadi **POINT** + teks nama
6. **Hasil import:**
   - **Point** → POINT / Block Ref + Teks nama (middle-center)
   - **LineString** → LWPOLYLINE
   - **Polygon** → LWPOLYLINE tertutup
   - Layer otomatis dibuat sesuai nama folder di KML
7. **Prompt Cleanup** *(opsional)*:
   ```
   Bersihkan objek POINT hasil import? [Y/N] <Y>:
   ```
   - `Y` → hapus semua objek POINT (tinggal teks + polyline)

---

## Command: `EXP_KML` — Export DWG ke KML

```
Ketik: EXP_KML ↵
```

### Alur:

1. **Select objects** — pilih entity yang mau di-export:
   - `LINE`, `LWPOLYLINE`, `POLYLINE`
   - `INSERT` (Block Reference)
   - `POINT`
   - `TEXT`, `MTEXT`
2. **Prompt CSF** — sama seperti import
3. **Prompt Lat/Lon** — bisa revisi koordinat langsung:
   ```
   Input Lat,Lon [Enter buat pakai: -6.21462,106.84513]:
   ```
4. **Auto styling:**
   - Setiap layer CAD → dicek ke `KML_StyleConfig.csv`
   - Ketemu → pakai style dari CSV (folder, warna, ikon, skala)
   - Gak ketemu → fallback default (nama folder = nama layer, warna putih, tanpa ikon)
5. **Simpan file** `.kml` — default di folder DWG

---

## KML_StyleConfig.csv — Aturan Styling

### Format:
```csv
Layer_CAD,Folder_KML,Warna_Hex,Scale_Icon,URL_Icon
```

| Kolom | Keterangan | Contoh |
|-------|-----------|--------|
| `Layer_CAD` | Nama layer di AutoCAD (CASE-INSENSITIVE) | `NEW POLE 9-4` |
| `Folder_KML` | Nama folder di Google Earth | `NEW POLE 9-4` |
| `Warna_Hex` | Warna RRGGBB (tanpa `#`) | `FF0000` (merah) |
| `Scale_Icon` | Skala ikon (1.0 = normal) | `0.8` |
| `URL_Icon` | URL ikon marker Google Maps | `http://maps.google.com/...png` |

### Fitur CSV:

- **Merge layer**: beberapa layer CAD bisa diarahkan ke **1 folder KML yang sama**
  ```csv
  NEW POLE 9-4,NEW POLE 9-4,FF0000,1.0,http://...
  NEW POLE 9m(4 inches),NEW POLE 9-4,FF0000,1.0,http://...
  ```
- **Ikon kosong**: isi URL dengan `-` kalau gak mau ikon
- **Baris komentar**: awali dengan `#`
- **Warna otomatis konversi** RGB → AABBGGRR (format KML)

### Saat Ini Sudah Diindeks:

File CSV yang disertakan **sudah terisi untuk project FTTH MyRepublic**, mencakup layer-layer seperti:
- `NEW POLE 9-4`, `NEW POLE 7-4`, `NEW POLE 7m`, `PROPOSED NEW POLE`
- `CODING FDT`, `CODING FAT FDT 1`
- `FAT AREA A`, `FAT AREA B`
- `FO 48 CORE`, `FO CABLE`
- `SLING WIRE A`, `SLING WIRE B`
- `ODP 8`, `ODP 16`
- `Home Number`, `Jumlah Coverage`
- …dan banyak lagi

### Mau Nambahin Style Sendiri?

**Gampang.** Tinggal tambah baris baru di CSV:

```csv
NAMA_LAYER_KAMU,NAMA_FOLDER_DI_KML,WARNA_HEX,SKALA,URL_ICON
```

Contoh — nambahin layer "Tiang Baru 12m" dengan warna biru:
```csv
Tiang Baru 12m,Tiang Baru,0000FF,1.0,http://maps.google.com/mapfiles/kml/shapes/placemark_circle.png
```

> **Tips:** Satu folder KML bisa dipake banyak layer CAD. Tinggal samain `Folder_KML`-nya.

---

## IDXLAYERS -- Helper Pendataan Layer

Sebelum nambahin style custom di `KML_StyleConfig.csv`, kamu perlu tahu nama-nama layer yang ada di file DWG kamu. Daripada ngetik satu-satu, pakai `IDXLAYERS.lsp`.

### Cara Pakai:

```
APPLOAD -> pilih "IDXLAYERS.lsp" -> Load
Ketik: IDXLAYERS
Pilih lokasi simpan file CSV/TXT
```

Hasilnya berupa file CSV dengan format:
```csv
No,Nama Layer
1,NEW POLE 9-4
2,CODING FDT
3,FAT AREA A
...
```

### Langsung Copy ke KML_StyleConfig.csv:

Dari daftar yang dihasilkan, kamu tinggal:
1. Copy nama layer yang mau distyling
2. Paste ke `KML_StyleConfig.csv`
3. Tambahin kolom `Folder_KML`, `Warna_Hex`, `Scale_Icon`, `URL_Icon`

Contoh hasil akhir di CSV:
```csv
NEW POLE 9-4,NEW POLE 9-4,FF0000,1.0,http://maps.google.com/mapfiles/kml/shapes/placemark_circle.png
CODING FDT,CODING FDT,0000AA,1.0,http://maps.google.com/mapfiles/kml/shapes/cross-hairs.png
FAT AREA A,FAT AREA,00FFFF,1.0,http://maps.google.com/mapfiles/kml/shapes/triangle.png
```

---

## Troubleshooting

| Masalah | Solusi |
|---------|--------|
| **Peta gak sinkron / posisi geser** | 1. Cek `UNITS` → harus **Meters** <br> 2. Cek `GEOGRAPHICLOCATION` → GIS Coordinate System harus benar |
| **Skala beda (terlalu besar/kecil)** | Cek `UNITS` → harus Meters, bukan Millimeters |
| **Gagal import KML** | Buka dulu file KML di **Google Earth** — pastiin gak corrupt |
| **Style gak muncul pas export** | Cek `KML_StyleConfig.csv` ada di folder yang bener (lihat [Instalasi](#2-letakkan-csv-di-lokasi-yang-tepat)) |
| **CSV gak kebaca** | Pastiin nama file persis: `KML_StyleConfig.csv` (case-insensitive) |
| **"No valid Placemark data found"** | File KML mungkin kosong atau formatnya gak standar |
| **"Cannot create MSXML COM object"** | Langka — restart AutoCAD |

---

## Tips & Workflow

### Cara Nentuin CSF (Coordinate Scale Factor) yang Pas
CSF adalah faktor koreksi untuk mengatasi perbedaan perhitungan jarak antara lengkungan bumi (Google Earth 3D) dengan bidang datar (AutoCAD 2D). 

**Langkah-langkah mencari nilai CSF di area project:**

1. **Ukur Jarak Asli (Google Earth):** Buat garis lurus (menggunakan *Ruler/Measure Tool*) membentang sejauh beberapa kilometer di area project kamu. Save sebagai file `.kml` dan catat jaraknya.
   *(Contoh: Jarak GE = 83492 meter).*

2. **Import ke AutoCAD (Tanpa Koreksi):** Gunakan command `IMP_KML` dan masukkan file KML tadi. Saat muncul prompt CSF, langsung tekan **Enter** untuk menggunakan nilai *default* `1.0`.

3. **Ukur Jarak CAD:** Gunakan command `DIST` di AutoCAD, lalu ukur ujung ke ujung garis hasil import tadi. Catat hasilnya.
   *(Contoh: Jarak CAD = 83501.0490 meter).*

4. **Hitung Nilai CSF:** Bagi jarak CAD dengan jarak Google Earth.
   `CSF = Jarak AutoCAD / Jarak Google Earth`
   *(Contoh: 83501.0490 / 83492 meters = 1.00010838)*

5. **Selesai!** Gunakan angka hasil pembagian tersebut sebagai nilai CSF untuk setiap proses Import/Export di area project yang sama.

### Workflow Bolak-Balik:

1. **Export** DWG → KML (pakai EXP_KML)
2. **Buka & cek** di Google Earth
3. Edit/verifikasi posisi
4. Kalau ada revisi di DWG → Export lagi
5. **Import** balik KML hasil survey → masuk ke DWG

### Block Reference untuk Simbol Sendiri:

Buat block di AutoCAD (misal: simbol tiang, ODP) → pas Import, pilih `Y` → block kamu langsung kepasang di setiap Placemark Point.

### Tips Hemat Waktu:

- **Save CSF** — tool nyimpen CSF terakhir, jadi gak perlu masukin ulang tiap kali
- **Save Lat/Lon** — sama, revisi terakhir otomatis jadi default berikutnya
- **Layer otomatis** — gak perlu bikin layer manual, tool bikinin sendiri sesuai folder KML

---

## Spesifikasi Teknis

| Fitur | Detail |
|--------|--------|
| **Software** | AutoCAD 2018+ (Windows) |
| **Format Import** | `.kml`, `.kmz` (auto-extract) |
| **Format Export** | `.kml` |
| **Geometri Import** | Point, LineString, Polygon → POINT/INSERT, LWPOLYLINE |
| **Geometri Export** | LINE, LWPOLYLINE, POLYLINE, INSERT, POINT, TEXT, MTEXT |
| **Parser KML** | MSXML2 (6.0 → 4.0 → 3.0 fallback) |
| **Ekstraksi KMZ** | Windows Shell.Application (built-in) |
| **Konversi Koordinat** | Vincenty-style ellipsoidal approximation |
| **GIS Tested** | UTM 51S (Gorontalo), UTM 48U (Jakarta/Tangerang) |

---

## Version History

| Version | Changes |
|---------|---------|
| **v1.2** | Fix Google Earth compatibility (atom:link, `'`, tab whitespace), robust whitespace handling, cleanup point feature |
| **v1.1** | CSV style config, CSF support, block reference import, geolocation fallback marker |
| **v1.0** | Initial release: basic import/export |

---

> **Dibuat untuk project FTTH MyRepublic — 2026**  
> Source code (`.lsp`) bersifat private. Untuk pengembangan lebih lanjut, hubungi developer.
> naradevane@gmail.com