# ============================================================
#  analisis_sppg_komprehensif.R
#
#  Analisis Ketimpangan Distribusi Dapur SPPG di Indonesia:
#  Tiga Dimensi Berbasis Populasi dan Satuan Pendidikan
#
#  Data yang dibutuhkan (simpan di folder yang sama):
#  1. Data_SPPG_Nasional.xlsx         — data 27.427 dapur SPPG
#  2. Data_penduduk_kab_kota_2026.xlsx — populasi per kab/kota BPS
#  3. Data_Sekolah_180526.xlsx        — satuan pendidikan Kemendikdasmen
#
#  Output: grafik PNG di folder kerja + ringkasan di Console
#
#  Repositori: github.com/yanuprasetyo/sppg-analysis
# ============================================================


# ── 0. INSTALL & LOAD PAKET ──────────────────────────────
# Jalankan baris install hanya sekali (hapus tanda # di depannya):
# install.packages(c("readxl","dplyr","tidyr","stringr",
#                    "ggplot2","scales","ineq","ggrepel"))

library(readxl)
library(dplyr)
library(tidyr)
library(stringr)
library(ggplot2)
library(scales)
library(ineq)
library(ggrepel)

cat("Paket berhasil dimuat.\n")


# ── 1. LOAD DATA ─────────────────────────────────────────

# -- 1a. Data SPPG --
sppg_raw <- read_excel("Data_SPPG_Nasional.xlsx")

# -- 1b. Data populasi per kab/kota --
pop_raw <- read_excel("Data_penduduk_kab_kota_2026.xlsx")

# -- 1c. Data sekolah --
sekolah_raw <- read_excel("Data_Sekolah_180526.xlsx")

cat("Data berhasil dimuat.\n")
cat("SPPG     :", nrow(sppg_raw), "baris\n")
cat("Populasi :", nrow(pop_raw),  "baris\n")
cat("Sekolah  :", nrow(sekolah_raw), "baris\n")


# ── 2. BERSIHKAN DATA ────────────────────────────────────

# -- 2a. Agregasi SPPG per provinsi --
sppg_agg <- sppg_raw %>%
  rename(provinsi = `Provinsi SPPG`) %>%
  mutate(
    provinsi = str_squish(str_to_upper(provinsi)),
    provinsi = ifelse(str_detect(provinsi, "^P A P U A$"), "PAPUA", provinsi),
    provinsi = case_when(
      provinsi == "DI YOGYAKARTA" ~ "DAERAH ISTIMEWA YOGYAKARTA",
      TRUE ~ provinsi
    )
  ) %>%
  count(provinsi, name = "jumlah_sppg")

cat("\nJumlah provinsi SPPG:", nrow(sppg_agg), "\n")

# -- 2b. Populasi: agregasi ke level provinsi --
pop_prov <- pop_raw %>%
  rename(provinsi = 1, kabkota = 2, populasi = 3) %>%
  mutate(
    populasi = as.numeric(populasi),
    provinsi = str_squish(str_to_upper(as.character(provinsi)))
  ) %>%
  filter(!is.na(populasi), populasi > 0) %>%
  group_by(provinsi) %>%
  summarise(populasi = sum(populasi), .groups = "drop") %>%
  # Standarisasi nama agar cocok dengan data SPPG
  mutate(provinsi = case_when(
    provinsi == "NTB"             ~ "NUSA TENGGARA BARAT",
    provinsi == "NTT"             ~ "NUSA TENGGARA TIMUR",
    provinsi == "BANGKA BELITUNG" ~ "KEPULAUAN BANGKA BELITUNG",
    TRUE ~ provinsi
  ))

cat("Jumlah provinsi populasi:", nrow(pop_prov), "\n")

# -- 2c. Data sekolah: bersihkan header & hitung sekolah MBG --
# Rename kolom berdasarkan posisi (file Excel punya baris judul di atas)
colnames(sekolah_raw) <- c("kode","nama_wilayah","TK","KB","TPA","SPS",
                            "SD","SMP","SMA","SMK","SLB","Dikmas","Total")

sekolah <- sekolah_raw %>%
  filter(
    !is.na(kode),
    !str_detect(as.character(kode), "(?i)kode|wilayah|sumber|pembaruan|jumlah"),
    str_detect(as.character(kode), "^[0-9]")
  ) %>%
  mutate(across(c(SD, SMP, SMA, SMK, Total), as.numeric)) %>%
  mutate(
    # Sekolah sasaran MBG = SD + SMP + SMA + SMK
    sekolah_mbg  = SD + SMP + SMA + SMK,
    provinsi_key = str_squish(str_to_upper(
      str_remove(as.character(nama_wilayah), "(?i)^prov\\.\\s*")
    )),
    provinsi_key = case_when(
      provinsi_key == "D.K.I. JAKARTA"  ~ "DKI JAKARTA",
      provinsi_key == "D.I. YOGYAKARTA" ~ "DAERAH ISTIMEWA YOGYAKARTA",
      TRUE ~ provinsi_key
    )
  )

cat("Jumlah provinsi sekolah:", nrow(sekolah), "\n")
cat("Total sekolah MBG nasional:",
    format(sum(sekolah$sekolah_mbg, na.rm = TRUE), big.mark = "."), "\n")


# ── 3. GABUNGKAN 3 DATASET ───────────────────────────────
data_kompr <- sppg_agg %>%
  left_join(pop_prov, by = "provinsi") %>%
  left_join(
    sekolah %>% select(provinsi_key, sekolah_mbg, SD, SMP, SMA, SMK),
    by = c("provinsi" = "provinsi_key")
  ) %>%
  mutate(
    rasio_per_10rb   = jumlah_sppg / populasi * 10000,
    rasio_per_100skl = jumlah_sppg / sekolah_mbg * 100,
    sekolah_per_sppg = sekolah_mbg / jumlah_sppg,
    kategori_beban   = factor(case_when(
      sekolah_per_sppg <= 10 ~ "Ringan (≤10)",
      sekolah_per_sppg <= 20 ~ "Sedang (11–20)",
      sekolah_per_sppg <= 35 ~ "Berat (21–35)",
      TRUE                   ~ "Sangat Berat (>35)"
    ), levels = c("Ringan (≤10)", "Sedang (11–20)",
                  "Berat (21–35)", "Sangat Berat (>35)"))
  )

# Verifikasi
cat("\n=== VERIFIKASI DATA GABUNGAN ===\n")
cat("Baris data gabungan :", nrow(data_kompr), "\n")
cat("Missing populasi    :", sum(is.na(data_kompr$populasi)), "\n")
cat("Missing sekolah     :", sum(is.na(data_kompr$sekolah_mbg)), "\n")

if (sum(is.na(data_kompr$populasi)) > 0) {
  cat("Provinsi missing populasi:\n")
  print(data_kompr %>% filter(is.na(populasi)) %>% pull(provinsi))
}


# ── 4. HITUNG INDEKS GINI ────────────────────────────────
g_absolut  <- Gini(data_kompr$jumlah_sppg)
g_pddk     <- Gini(na.omit(data_kompr$rasio_per_10rb))
g_sekolah  <- Gini(na.omit(data_kompr$rasio_per_100skl))

cat("\n========================================\n")
cat("Gini jumlah absolut          :", round(g_absolut, 4), "\n")
cat("Gini per 10.000 penduduk     :", round(g_pddk,    4), "\n")
cat("Gini per 100 sekolah MBG     :", round(g_sekolah, 4), "\n")
cat("========================================\n")
cat("Rata-rata nasional sekolah/SPPG:",
    round(sum(data_kompr$sekolah_mbg, na.rm=TRUE) /
          sum(data_kompr$jumlah_sppg), 1), "\n")
cat("Median sekolah/SPPG          :",
    round(median(data_kompr$sekolah_per_sppg, na.rm=TRUE), 1), "\n")
cat("Beban terberat               :",
    round(max(data_kompr$sekolah_per_sppg, na.rm=TRUE), 1), "-",
    data_kompr$provinsi[which.max(data_kompr$sekolah_per_sppg)], "\n")
cat("Beban teringan               :",
    round(min(data_kompr$sekolah_per_sppg, na.rm=TRUE), 1), "-",
    data_kompr$provinsi[which.min(data_kompr$sekolah_per_sppg)], "\n")


# ── 5. VISUALISASI ───────────────────────────────────────

# Palet warna kategori beban
warna_kat <- c(
  "Ringan (≤10)"       = "#1a9641",
  "Sedang (11–20)"     = "#fdae61",
  "Berat (21–35)"      = "#d7191c",
  "Sangat Berat (>35)" = "#7B0000"
)

# Fungsi nama pendek provinsi
nama_pendek <- function(p) case_when(
  p == "DAERAH ISTIMEWA YOGYAKARTA" ~ "DIY",
  p == "DKI JAKARTA"                ~ "DKI Jakarta",
  p == "KEPULAUAN BANGKA BELITUNG"  ~ "Kep. Babel",
  p == "KEPULAUAN RIAU"             ~ "Kep. Riau",
  p == "KALIMANTAN BARAT"           ~ "Kalbar",
  p == "KALIMANTAN TIMUR"           ~ "Kaltim",
  p == "KALIMANTAN TENGAH"          ~ "Kalteng",
  p == "KALIMANTAN SELATAN"         ~ "Kalsel",
  p == "KALIMANTAN UTARA"           ~ "Kaltara",
  p == "SULAWESI SELATAN"           ~ "Sulsel",
  p == "SULAWESI TENGAH"            ~ "Sulteng",
  p == "SULAWESI UTARA"             ~ "Sulut",
  p == "SULAWESI TENGGARA"          ~ "Sultra",
  p == "SULAWESI BARAT"             ~ "Sulbar",
  p == "SUMATERA UTARA"             ~ "Sumut",
  p == "SUMATERA BARAT"             ~ "Sumbar",
  p == "SUMATERA SELATAN"           ~ "Sumsel",
  p == "NUSA TENGGARA BARAT"        ~ "NTB",
  p == "NUSA TENGGARA TIMUR"        ~ "NTT",
  p == "PAPUA BARAT DAYA"           ~ "Papua BD",
  p == "PAPUA TENGAH"               ~ "Papua Tgh",
  p == "PAPUA SELATAN"              ~ "Papua Sel",
  p == "PAPUA PEGUNUNGAN"           ~ "Papua Peg",
  p == "PAPUA BARAT"                ~ "Papua Barat",
  p == "PAPUA"                      ~ "Papua",
  TRUE ~ str_to_title(p)
)

# Tema grafik
tema <- theme_minimal(base_size = 11) +
  theme(
    plot.title    = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "gray40", size = 10),
    plot.caption  = element_text(color = "gray50", size = 9),
    panel.grid.minor = element_blank()
  )

# -- Grafik 1: Bar chart beban sekolah per SPPG --
rata2_nasional <- sum(data_kompr$sekolah_mbg, na.rm=TRUE) /
                  sum(data_kompr$jumlah_sppg)

g1 <- ggplot(data_kompr,
    aes(x = reorder(str_to_title(provinsi), -sekolah_per_sppg),
        y = sekolah_per_sppg, fill = kategori_beban)) +
  geom_col(width = 0.7) +
  geom_hline(yintercept = rata2_nasional,
             linetype = "dashed", color = "gray30", linewidth = 0.8) +
  annotate("text", x = 36, y = rata2_nasional + 2.5,
           label = paste0("Rata-rata nasional: ", round(rata2_nasional, 1)),
           size = 3.2, color = "gray30", fontface = "italic") +
  geom_text(aes(label = round(sekolah_per_sppg, 1)),
            hjust = -0.15, size = 2.7) +
  coord_flip() +
  scale_fill_manual(values = warna_kat) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.18))) +
  labs(
    title    = "Beban Sekolah MBG per Dapur SPPG per Provinsi",
    subtitle = "Semakin tinggi = satu dapur melayani lebih banyak sekolah",
    x = NULL, y = "Jumlah sekolah MBG per dapur SPPG",
    fill     = "Kategori beban",
    caption  = "Sekolah MBG = SD+SMP+SMA+SMK | Sumber: SPPG & Kemendikdasmen 2026"
  ) +
  tema +
  theme(legend.position = "bottom",
        panel.grid.major.y = element_blank())

print(g1)
ggsave("grafik_beban_sekolah.png", g1,
       width = 11, height = 12, dpi = 300, bg = "white")
cat("Grafik 1 tersimpan: grafik_beban_sekolah.png\n")


# -- Grafik 2: Lorenz Curve 3 dimensi --
lc1 <- Lc(data_kompr$jumlah_sppg)
lc2 <- Lc(na.omit(data_kompr$rasio_per_10rb))
lc3 <- Lc(na.omit(data_kompr$rasio_per_100skl))

lc_df <- bind_rows(
  data.frame(p = lc1$p, L = lc1$L,
             dimensi = paste0("Absolut (G=", round(g_absolut, 3), ")")),
  data.frame(p = lc2$p, L = lc2$L,
             dimensi = paste0("Per 10rb pddk (G=", round(g_pddk, 3), ")")),
  data.frame(p = lc3$p, L = lc3$L,
             dimensi = paste0("Per 100 sekolah (G=", round(g_sekolah, 3), ")"))
)

g2 <- ggplot(lc_df, aes(x = p, y = L, color = dimensi, linetype = dimensi)) +
  geom_line(linewidth = 1.1) +
  geom_abline(slope = 1, intercept = 0,
              linetype = "dotted", color = "gray55", linewidth = 0.7) +
  scale_color_manual(values = c("#C00000", "#185FA5", "#0F6E56")) +
  scale_x_continuous(labels = percent_format()) +
  scale_y_continuous(labels = percent_format()) +
  labs(
    title    = "Lorenz Curve: Tiga Dimensi Pengukuran Ketimpangan SPPG",
    subtitle = "Antar 38 provinsi se-Indonesia",
    x = "Kumulatif % provinsi", y = "Kumulatif % SPPG",
    color = NULL, linetype = NULL,
    caption  = "Sumber: Data SPPG, BPS 2026, Kemendikdasmen 2026"
  ) +
  tema +
  theme(legend.position = "bottom")

print(g2)
ggsave("grafik_lorenz_3dimensi.png", g2,
       width = 9, height = 7, dpi = 300, bg = "white")
cat("Grafik 2 tersimpan: grafik_lorenz_3dimensi.png\n")


# -- Grafik 3: Scatter plot rasio per penduduk vs per sekolah --
g3 <- data_kompr %>%
  filter(!is.na(rasio_per_10rb)) %>%
  mutate(label = nama_pendek(provinsi)) %>%
  ggplot(aes(x = rasio_per_10rb, y = rasio_per_100skl,
             color = kategori_beban)) +
  geom_vline(xintercept = mean(data_kompr$rasio_per_10rb, na.rm=TRUE),
             linetype = "dashed", color = "gray70", linewidth = 0.5) +
  geom_hline(yintercept = mean(data_kompr$rasio_per_100skl, na.rm=TRUE),
             linetype = "dashed", color = "gray70", linewidth = 0.5) +
  geom_point(size = 3, alpha = 0.85) +
  geom_text_repel(aes(label = label), size = 2.8, max.overlaps = 38,
    segment.size = 0.3, segment.color = "gray60",
    box.padding = 0.4, point.padding = 0.2) +
  scale_color_manual(values = warna_kat) +
  labs(
    title    = "Rasio SPPG per Penduduk vs per Sekolah MBG",
    subtitle = "Garis putus-putus = rata-rata nasional | Setiap titik = satu provinsi",
    x = "SPPG per 10.000 penduduk",
    y = "SPPG per 100 sekolah MBG",
    color    = "Kategori beban",
    caption  = "Sumber: Data SPPG, BPS 2026, Kemendikdasmen 2026"
  ) +
  tema +
  theme(legend.position = "bottom")

print(g3)
ggsave("grafik_scatter_pddk_vs_sekolah.png", g3,
       width = 10, height = 8, dpi = 300, bg = "white")
cat("Grafik 3 tersimpan: grafik_scatter_pddk_vs_sekolah.png\n")


# -- Grafik 4: Bar chart jumlah SPPG absolut per provinsi --
sppg_prov_plot <- data_kompr %>%
  arrange(desc(jumlah_sppg)) %>%
  mutate(persen = round(jumlah_sppg / sum(jumlah_sppg) * 100, 1))

g4 <- ggplot(sppg_prov_plot,
    aes(x = reorder(str_to_title(provinsi), jumlah_sppg),
        y = jumlah_sppg)) +
  geom_col(fill = "#185FA5", width = 0.7) +
  geom_text(aes(label = format(jumlah_sppg, big.mark = ".")),
            hjust = -0.1, size = 2.8) +
  coord_flip() +
  scale_y_continuous(
    labels = comma_format(big.mark = "."),
    expand = expansion(mult = c(0, 0.15))
  ) +
  labs(
    title    = "Jumlah Dapur SPPG per Provinsi",
    subtitle = paste0("Total: ",
      format(sum(sppg_prov_plot$jumlah_sppg), big.mark="."),
      " dapur di 38 provinsi"),
    x = NULL, y = "Jumlah SPPG",
    caption  = "Sumber: Data SPPG Nasional"
  ) +
  tema

print(g4)
ggsave("grafik_sppg_per_provinsi.png", g4,
       width = 10, height = 12, dpi = 300, bg = "white")
cat("Grafik 4 tersimpan: grafik_sppg_per_provinsi.png\n")


# ── 6. EKSPOR TABEL RINGKASAN ────────────────────────────
tabel_output <- data_kompr %>%
  mutate(
    nama_provinsi    = str_to_title(provinsi),
    rasio_per_10rb   = round(rasio_per_10rb, 4),
    rasio_per_100skl = round(rasio_per_100skl, 4),
    sekolah_per_sppg = round(sekolah_per_sppg, 1)
  ) %>%
  select(nama_provinsi, jumlah_sppg, populasi, sekolah_mbg,
         rasio_per_10rb, rasio_per_100skl, sekolah_per_sppg,
         kategori_beban) %>%
  arrange(sekolah_per_sppg)

write.csv(tabel_output, "tabel_komprehensif_sppg.csv",
          row.names = FALSE, fileEncoding = "UTF-8")
cat("Tabel tersimpan: tabel_komprehensif_sppg.csv\n")


# ── 7. RINGKASAN AKHIR ───────────────────────────────────
cat("\n")
cat("================================================\n")
cat("           RINGKASAN HASIL ANALISIS            \n")
cat("================================================\n")
cat("Total SPPG nasional    :", format(sum(data_kompr$jumlah_sppg), big.mark="."), "\n")
cat("Jumlah provinsi        :", nrow(data_kompr), "\n")
cat("Total sekolah MBG      :", format(sum(data_kompr$sekolah_mbg, na.rm=TRUE), big.mark="."), "\n")
cat("Total populasi         :", format(sum(data_kompr$populasi, na.rm=TRUE), big.mark="."), "\n")
cat("------------------------------------------------\n")
cat("Gini absolut           :", round(g_absolut, 4), "\n")
cat("Gini per 10rb pddk     :", round(g_pddk,    4), "\n")
cat("Gini per 100 sekolah   :", round(g_sekolah, 4), "\n")
cat("------------------------------------------------\n")
cat("Beban terberat         :",
    round(max(data_kompr$sekolah_per_sppg, na.rm=TRUE), 1), "—",
    data_kompr$provinsi[which.max(data_kompr$sekolah_per_sppg)], "\n")
cat("Beban teringan         :",
    round(min(data_kompr$sekolah_per_sppg, na.rm=TRUE), 1), "—",
    data_kompr$provinsi[which.min(data_kompr$sekolah_per_sppg)], "\n")
cat("================================================\n")
cat("Selesai! Output tersimpan di folder kerja.\n")
