# Analisis Ketimpangan Distribusi Dapur SPPG di Indonesia

> Kode R untuk mereproduksi seluruh analisis dalam paper:
> **"Ketimpangan Distribusi Dapur Satuan Pelayanan Pemenuhan Gizi (SPPG) di Indonesia: Analisis Tiga Dimensi Berbasis Populasi dan Satuan Pendidikan"**

---

## Deskripsi

Repository ini berisi kode R lengkap untuk menganalisis distribusi **27.427 dapur SPPG** (Satuan Pelayanan Pemenuhan Gizi) program **Makan Bergizi Gratis (MBG)** di seluruh Indonesia, mencakup 38 provinsi. Analisis mengintegrasikan tiga sumber data:

1. Data distribusi SPPG nasional
2. Data populasi per kabupaten/kota BPS 2026
3. Data jumlah satuan pendidikan Kemendikdasmen (18 Mei 2026)

### Temuan Utama

| Dimensi Pengukuran | Nilai Gini | Kategori |
|--------------------|------------|----------|
| Jumlah absolut | 0,680 | Sangat Tinggi |
| Per 10.000 penduduk | 0,222 | Rendah–Sedang |
| Per 100 sekolah MBG | 0,278 | Sedang |

- Rata-rata nasional: **10,3 sekolah per dapur SPPG**
- Beban tertinggi: **Papua Pegunungan (79,5 sekolah/dapur)**
- Beban terendah: **Jawa Barat (6,3 sekolah/dapur)**

---

## Struktur Repository

```
sppg-analysis/
│
├── README.md                          ← dokumen ini
├── LICENSE                            ← lisensi MIT
├── .gitignore                         ← file yang dikecualikan dari Git
├── CITATION.cff                       ← format sitasi akademik
│
├── analisis_sppg_komprehensif.R       ← SKRIP UTAMA (jalankan ini)
│
└── data/
    └── README_data.md                 ← panduan mendapatkan data
```

---

## Cara Menggunakan

### 1. Clone repository

```bash
git clone https://github.com/yanuprasetyo/sppg-analysis.git
cd sppg-analysis
```

### 2. Siapkan data

Unduh tiga file data dan simpan **di folder yang sama** dengan skrip R:

| Nama File | Sumber | Keterangan |
|-----------|--------|------------|
| `Data_SPPG_Nasional.xlsx` | [BGN](https://bgn.go.id) | 27.427 titik dapur SPPG |
| `Data_penduduk_kab_kota_2026.xlsx` | [BPS](https://bps.go.id) | Populasi per kab/kota 2026 |
| `Data_Sekolah_180526.xlsx` | [Kemendikdasmen](https://data.kemdikbud.go.id) | Jumlah satuan pendidikan |

> Lihat `data/README_data.md` untuk panduan lengkap mengunduh setiap file.

### 3. Install paket R

Buka R atau RStudio, jalankan sekali:

```r
install.packages(c("readxl", "dplyr", "tidyr", "stringr",
                   "ggplot2", "scales", "ineq", "ggrepel"))
```

### 4. Jalankan analisis

```r
source("analisis_sppg_komprehensif.R")
```

Atau buka file di RStudio dan klik **Source**.

### 5. Output

Setelah berjalan, file berikut akan tersimpan di folder kerja:

| File | Keterangan |
|------|------------|
| `grafik_beban_sekolah.png` | Bar chart beban sekolah per dapur per provinsi |
| `grafik_lorenz_3dimensi.png` | Lorenz Curve tiga dimensi ketimpangan |
| `grafik_scatter_pddk_vs_sekolah.png` | Scatter plot rasio per penduduk vs per sekolah |
| `grafik_sppg_per_provinsi.png` | Bar chart jumlah SPPG absolut per provinsi |
| `tabel_komprehensif_sppg.csv` | Tabel ringkasan semua variabel per provinsi |

---

## Paket R yang Digunakan

| Paket | Fungsi |
|-------|--------|
| `readxl` | Membaca file Excel |
| `dplyr` | Manipulasi dan transformasi data |
| `tidyr` | Reshape data |
| `stringr` | Manipulasi teks dan standarisasi nama wilayah |
| `ggplot2` | Visualisasi grafik |
| `scales` | Format angka dan persentase di grafik |
| `ineq` | Menghitung Gini coefficient dan Lorenz Curve |
| `ggrepel` | Label titik yang tidak tumpang tindih di scatter plot |

---

## Lingkungan Komputasi

```
R version  : 4.6.0
Platform   : Windows / macOS / Linux
IDE        : RStudio (direkomendasikan)
```

Untuk memastikan reprodusibilitas penuh dengan versi paket yang sama:

```r
install.packages("renv")
renv::snapshot()  # simpan versi paket saat ini
renv::restore()   # pulihkan versi yang sama di komputer lain
```

---

## Sitasi

Jika Anda menggunakan kode atau data dalam penelitian, mohon sitasi:

```
[Nama Penulis]. (2026). Ketimpangan Distribusi Dapur Satuan Pelayanan
Pemenuhan Gizi (SPPG) di Indonesia: Analisis Tiga Dimensi Berbasis
Populasi dan Satuan Pendidikan. [Nama Jurnal].
https://github.com/yanuprasetyo/sppg-analysis
```

Format BibTeX tersedia di file `CITATION.cff`.

---

## Lisensi

Kode dalam repository ini dilisensikan di bawah [MIT License](LICENSE).

Data BPS, Kemendikdasmen, dan BGN tunduk pada ketentuan penggunaan
masing-masing instansi dan **tidak disertakan** dalam repository ini.

---

## Kontak & Kontribusi

- **Issues**: [github.com/yanuprasetyo/sppg-analysis/issues](https://github.com/yanuprasetyo/sppg-analysis/issues)
- **Email**: [isi email Anda]

Pull request dan masukan analisis sangat disambut.
