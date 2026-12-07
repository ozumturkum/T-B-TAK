# Ortak yardımcı fonksiyonlar

suppressPackageStartupMessages({
  library(plm)
  library(lmtest)
  library(sandwich)
})

# Model formülü: eğitim değişkenleri + ölçek + kontroller
model_formulu <- function(egitim, ek = NULL, log_egitim = TRUE, nufus = NUFUS_15) {
  egt <- if (log_egitim) paste0("ln_", egitim) else egitim
  sag <- c(egt, paste0("ln_", nufus), paste0("ln_", KONTROLLER_LOG), KONTROLLER, ek)
  reformulate(sag, response = BAGIMLI)
}

# İl düzeyinde kümelenmiş, değişen varyansa ve otokorelasyona dirençli standart hatalar
robust_vcov <- function(m) {
  vcovHC(m, method = "arellano", type = "HC1", cluster = "group")
}

# Katsayı tablosu (dirençli standart hatalarla)
katsayi_tablosu <- function(m, model_adi = deparse(substitute(m))) {
  ct <- coeftest(m, vcov. = robust_vcov(m))
  data.frame(
    model    = model_adi,
    degisken = rownames(ct),
    tahmin   = ct[, 1],
    std_hata = ct[, 2],
    t        = ct[, 3],
    p        = ct[, 4],
    row.names = NULL
  )
}

# Test sonucunu tek satıra çevir
test_satiri <- function(ad, test, h0) {
  if (inherits(test, "error")) {
    return(data.frame(test = ad, istatistik = NA, p = NA, h0 = h0,
                      not = conditionMessage(test)))
  }
  if (inherits(test, "purtest")) test <- test$statistic
  data.frame(test = ad, istatistik = unname(test$statistic),
             p = unname(test$p.value), h0 = h0, not = "")
}

tablo_yaz <- function(df, dosya) {
  dir.create(CIKTI, recursive = TRUE, showWarnings = FALSE)
  yol <- file.path(CIKTI, dosya)
  write.csv(df, yol, row.names = FALSE, fileEncoding = "UTF-8")
  message("Yazıldı: ", yol)
}

panel_oku <- function() {
  yol <- "data/processed/panel.rds"
  if (!file.exists(yol)) stop("Önce R/01_veri_hazirlama.R çalıştırılmalı.")
  readRDS(yol)
}
