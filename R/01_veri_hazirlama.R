# İP-1: Veri setini okuma, kontrol etme ve panel formatına getirme
source("R/ayarlar.R")
source("R/fonksiyonlar.R")

if (!file.exists(VERI_DOSYASI)) {
  stop("Veri dosyası bulunamadı: ", VERI_DOSYASI,
       "\nDosyayı data/raw/ klasörüne koy veya R/ayarlar.R'de yolu düzelt.")
}

ham <- if (grepl("\\.csv$", VERI_DOSYASI, ignore.case = TRUE)) {
  read.csv(VERI_DOSYASI, fileEncoding = "UTF-8", check.names = FALSE)
} else {
  as.data.frame(readxl::read_excel(VERI_DOSYASI, sheet = VERI_SAYFASI))
}

gerekli <- unique(c(IL, YIL, BAGIMLI, EGITIM_TOPLAM, EGITIM_KADIN, EGITIM_ERKEK,
                    EGITIM_PAY, NUFUS_15, NUFUS_15_K, NUFUS_15_E, KONTROLLER_LOG, KONTROLLER))
eksik <- setdiff(gerekli, names(ham))
if (length(eksik) > 0) {
  stop("Veride bulunamayan sütunlar (R/ayarlar.R'deki adları güncelle):\n  ",
       paste(eksik, collapse = "\n  "))
}
veri <- ham[, gerekli]

# Tekrarlanan il-yıl kontrolü
cift <- duplicated(veri[, c(IL, YIL)])
if (any(cift)) stop(sum(cift), " adet tekrarlanan il-yıl satırı var.")

# Denge kontrolü: 81 il x 12 yıl = 972 bekleniyor
n_il  <- length(unique(veri[[IL]]))
n_yil <- length(unique(veri[[YIL]]))
cat(sprintf("İl: %d | Yıl: %d (%s-%s) | Gözlem: %d (beklenen %d)\n",
            n_il, n_yil, min(veri[[YIL]]), max(veri[[YIL]]), nrow(veri), n_il * n_yil))

# Log dönüşümleri (sıfır veya negatif değer NA olur ve uyarı verilir)
log_al <- function(x, ad) {
  sorunlu <- sum(x <= 0, na.rm = TRUE)
  if (sorunlu > 0) warning(ad, ": ", sorunlu, " gözlem sıfır/negatif, log NA yapıldı.")
  ifelse(x > 0, log(x), NA_real_)
}
for (v in c(EGITIM_TOPLAM, EGITIM_KADIN, EGITIM_ERKEK, NUFUS_15, NUFUS_15_K, NUFUS_15_E,
            KONTROLLER_LOG)) {
  veri[[paste0("ln_", v)]] <- log_al(veri[[v]], v)
}

# COVID-19 kuklası (yalnızca yıl etkisi olmayan modellerde kullanılır)
veri$covid <- as.integer(veri[[YIL]] == 2020)

# Eksik gözlem raporu
eksik_oran <- colMeans(is.na(veri))
eksik_rapor <- data.frame(degisken = names(eksik_oran),
                          eksik_gozlem = colSums(is.na(veri)),
                          eksik_yuzde = round(100 * eksik_oran, 1),
                          row.names = NULL)
eksik_rapor <- eksik_rapor[order(-eksik_rapor$eksik_yuzde), ]
tablo_yaz(eksik_rapor, "eksik_gozlem_raporu.csv")

panel <- pdata.frame(veri, index = c(IL, YIL))
cat("Dengeli panel mi?", is.pbalanced(panel), "\n")

dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)
saveRDS(panel, "data/processed/panel.rds")
message("Kaydedildi: data/processed/panel.rds")
