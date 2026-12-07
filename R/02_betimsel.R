# İP-2: Tanımlayıcı istatistikler (ortalama, std. sapma, min-max)
source("R/ayarlar.R")
source("R/fonksiyonlar.R")

panel <- panel_oku()
df <- as.data.frame(panel)

degiskenler <- c(BAGIMLI, EGITIM_TOPLAM, EGITIM_KADIN, EGITIM_ERKEK, EGITIM_PAY,
                 NUFUS_15, NUFUS_15_K, NUFUS_15_E, KONTROLLER_LOG, KONTROLLER)

betimsel <- do.call(rbind, lapply(degiskenler, function(v) {
  x <- as.numeric(df[[v]])
  data.frame(degisken = v,
             N = sum(!is.na(x)),
             ortalama = mean(x, na.rm = TRUE),
             std_sapma = sd(x, na.rm = TRUE),
             min = min(x, na.rm = TRUE),
             max = max(x, na.rm = TRUE))
}))
tablo_yaz(betimsel, "betimsel_istatistikler.csv")

# Yıllara göre bağımlı değişkenin ortalaması ve iller arası yayılımı (yakınsama için ilk bakış)
yillik <- aggregate(df[[BAGIMLI]], by = list(yil = df[[YIL]]),
                    FUN = function(x) c(ortalama = mean(x, na.rm = TRUE),
                                        std_sapma = sd(x, na.rm = TRUE)))
yillik <- data.frame(yil = yillik$yil, yillik$x)
tablo_yaz(yillik, "yillara_gore_kbgsyh.csv")
