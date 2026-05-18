# Panduan Data

File data **tidak disertakan** dalam repository ini karena ketentuan
lisensi masing-masing instansi sumber. Unduh secara mandiri dari
tautan berikut, lalu simpan di folder yang sama dengan skrip R.

---

## 1. Data SPPG Nasional

**Nama file:** `Data_SPPG_Nasional.xlsx`
**Sumber:** Badan Gizi Nasional (BGN)
**URL:** https://bgn.go.id
**Keterangan:** Data 27.427 titik dapur SPPG mencakup nama SPPG,
lokasi administratif (provinsi, kab/kota, kecamatan, kelurahan),
dan koordinat geografis (latitude, longitude).

---

## 2. Data Populasi per Kabupaten/Kota 2026

**Nama file:** `Data_penduduk_kab_kota_2026.xlsx`
**Sumber:** Badan Pusat Statistik (BPS)
**URL:** https://www.bps.go.id
**Cara unduh:**
1. Buka https://www.bps.go.id
2. Pilih menu Tabel Statistik → Kependudukan
3. Cari tabel "Jumlah Penduduk Menurut Kabupaten/Kota 2026"
4. Unduh format Excel

**Keterangan:** Data proyeksi penduduk per kabupaten/kota tahun 2026,
3 kolom: Provinsi, Kabupaten/Kota, Jumlah Penduduk.
Total 515 baris (kabupaten/kota).

---

## 3. Data Jumlah Satuan Pendidikan

**Nama file:** `Data_Sekolah_180526.xlsx`
**Sumber:** Kementerian Pendidikan Dasar dan Menengah (Kemendikdasmen)
**URL:** https://data.kemdikbud.go.id
**Cara unduh:**
1. Buka https://data.kemdikbud.go.id
2. Pilih menu Satuan Pendidikan → Jumlah Satuan Pendidikan
3. Filter: Wilayah = Semua Provinsi, Tahun = 2026
4. Unduh format Excel

**Keterangan:** Jumlah satuan pendidikan per provinsi berdasarkan
jenjang (TK, KB, SD, SMP, SMA, SMK, SLB, Dikmas) dan total.
Diunduh per 18 Mei 2026.

---

## Catatan Teknis

Ketiga file disimpan dalam format Excel (.xlsx) dengan struktur
header yang berbeda-beda. Skrip `analisis_sppg_komprehensif.R`
sudah menangani perbedaan struktur ini secara otomatis — tidak
perlu membersihkan file sebelum dijalankan.

Jika nama file yang diunduh berbeda dari yang tercantum di atas,
sesuaikan nama file di bagian **LOAD DATA** (Seksi 1) dalam skrip.
