# İP-3 (ilk adım): Havuzlanmış EKK, Sabit Etkiler ve Rassal Etkiler arasında seçim
source("R/ayarlar.R")
source("R/fonksiyonlar.R")

panel <- panel_oku()
f <- model_formulu(EGITIM_TOPLAM)

pooled <- plm(f, data = panel, model = "pooling")
fe     <- plm(f, data = panel, model = "within", effect = "individual")
fe_tw  <- plm(f, data = panel, model = "within", effect = "twoways")
re     <- tryCatch(plm(f, data = panel, model = "random", effect = "individual"),
                   error = function(e) e)

dene <- function(ifade) tryCatch(ifade, error = function(e) e)

testler <- rbind(
  test_satiri("F testi (FE vs havuzlanmış)", dene(pFtest(fe, pooled)),
              "İl etkileri yok, havuzlanmış EKK yeterli"),
  test_satiri("Breusch-Pagan LM (RE vs havuzlanmış)", dene(plmtest(pooled, type = "bp")),
              "Rassal il etkisi yok"),
  test_satiri("Hausman (FE vs RE)",
              if (inherits(re, "error")) re else dene(phtest(fe, re)),
              "RE tutarlı (FE ile RE farkı sistematik değil)"),
  test_satiri("Dirençli Hausman (yardımcı regresyon)",
              dene(phtest(f, data = panel, method = "aux",
                          vcov = function(x) vcovHC(x, method = "white2", type = "HC3"))),
              "RE tutarlı"),
  test_satiri("Yıl etkileri F testi (iki yönlü vs tek yönlü FE)", dene(pFtest(fe_tw, fe)),
              "Yıl etkileri yok")
)
print(testler, row.names = FALSE)
tablo_yaz(testler, "model_secim_testleri.csv")

p_h <- testler$p[testler$test == "Hausman (FE vs RE)"]
if (!is.na(p_h)) {
  cat(if (p_h < 0.05) "\nHausman: H0 reddedildi, Sabit Etkiler modeli tercih edilir.\n"
      else "\nHausman: H0 reddedilemedi, Rassal Etkiler modeli kullanılabilir.\n")
}
